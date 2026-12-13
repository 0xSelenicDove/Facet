// SPDX-License-Identifier: GPL-3.0-only
//
//  CardExtras.swift
//  Built-in card design gallery, text overlay rendering, bulk apply
//  helpers and named skin packs. Designs are drawn in code at
//  1536x969 so no large image assets are bundled.
//

import SwiftUI
import UIKit

// MARK: - Text overlay

enum TextOverlayPosition: String, CaseIterable, Identifiable {
    case top = "Top"
    case centre = "Centre"
    case bottom = "Bottom"
    var id: String { rawValue }
}

enum CardTextOverlay {
    /// Draws `text` over a rendered 1536x969 card PNG and returns new PNG data.
    static func applyingText(to pngData: Data, text: String, fontSize: CGFloat,
                             color: UIColor, position: TextOverlayPosition) -> Data? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let base = UIImage(data: pngData) else { return pngData }
        let size = Skins.cardSize
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            base.draw(in: CGRect(origin: .zero, size: size))
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .center
            paragraph.lineBreakMode = .byWordWrapping
            let shadow = NSShadow()
            shadow.shadowColor = UIColor.black.withAlphaComponent(0.45)
            shadow.shadowOffset = CGSize(width: 0, height: 4)
            shadow.shadowBlurRadius = 8
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: fontSize, weight: .heavy),
                .foregroundColor: color,
                .paragraphStyle: paragraph,
                .shadow: shadow,
            ]
            let inset: CGFloat = 90
            let maxRect = CGRect(x: inset, y: 0, width: size.width - inset * 2, height: size.height)
            let textHeight = (trimmed as NSString).boundingRect(
                with: CGSize(width: maxRect.width, height: size.height),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: attrs, context: nil).height
            let y: CGFloat
            switch position {
            case .top: y = 70
            case .centre: y = (size.height - textHeight) / 2
            case .bottom: y = size.height - textHeight - 70
            }
            (trimmed as NSString).draw(
                in: CGRect(x: maxRect.minX, y: y, width: maxRect.width, height: textHeight + 8),
                withAttributes: attrs)
        }
        return image.pngData()
    }
}

// MARK: - Built-in designs (drawn in code)

struct CardDesign: Identifiable {
    let id: String
    let name: String
    let headline: String
    let subline: String
    let topColor: UIColor
    let bottomColor: UIColor
    let textColor: UIColor
    let accentColor: UIColor

    func render() -> UIImage {
        let size = Skins.cardSize
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            let colors = [topColor.cgColor, bottomColor.cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                         colors: colors, locations: [0, 1]) {
                cg.drawLinearGradient(gradient, start: .zero,
                                      end: CGPoint(x: size.width, y: size.height), options: [])
            }
            // Diagonal accent stripes, kept away from the chip area (left middle).
            cg.saveGState()
            cg.setFillColor(accentColor.withAlphaComponent(0.16).cgColor)
            cg.rotate(by: -.pi / 9)
            for i in 4..<16 {
                cg.fill(CGRect(x: CGFloat(i) * 170, y: -500, width: 62, height: 2200))
            }
            cg.restoreGState()
            // Accent circles top-right / bottom-right.
            cg.setFillColor(accentColor.withAlphaComponent(0.28).cgColor)
            cg.fillEllipse(in: CGRect(x: size.width - 330, y: -150, width: 430, height: 430))
            cg.setFillColor(accentColor.withAlphaComponent(0.18).cgColor)
            cg.fillEllipse(in: CGRect(x: size.width - 230, y: size.height - 230, width: 330, height: 330))

            let paragraph = NSMutableParagraphStyle()
            paragraph.lineBreakMode = .byWordWrapping
            let headlineAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 118, weight: .heavy),
                .foregroundColor: textColor,
                .paragraphStyle: paragraph,
            ]
            let subAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 52, weight: .semibold),
                .foregroundColor: textColor.withAlphaComponent(0.85),
                .paragraphStyle: paragraph,
            ]
            // Headline on the right two-thirds so the chip (left) stays clear.
            let textX: CGFloat = 560
            let textWidth = size.width - textX - 80
            (headline as NSString).draw(
                in: CGRect(x: textX, y: 190, width: textWidth, height: 430),
                withAttributes: headlineAttrs)
            (subline as NSString).draw(
                in: CGRect(x: textX, y: size.height - 230, width: textWidth, height: 160),
                withAttributes: subAttrs)
        }
    }

    func pngData() -> Data? {
        Skins.png(from: render(), size: Skins.cardSize)
    }
}

enum CardDesignGallery {
    static let designs: [CardDesign] = [
        CardDesign(id: "broke", name: "Can't Be Broke",
                   headline: "U CAN'T BE BROKE IF U DON'T CHECK UR BANK ACCOUNT",
                   subline: "balance: vibes only",
                   topColor: UIColor(red: 0.98, green: 0.80, blue: 0.10, alpha: 1),
                   bottomColor: UIColor(red: 0.96, green: 0.55, blue: 0.08, alpha: 1),
                   textColor: UIColor(red: 0.08, green: 0.08, blue: 0.10, alpha: 1),
                   accentColor: .white),
        CardDesign(id: "processing", name: "Processing…",
                   headline: "MY BANK ACCOUNT: PROCESSING…",
                   subline: "savings: 0% · snacks: 100%",
                   topColor: UIColor(red: 0.96, green: 0.93, blue: 0.87, alpha: 1),
                   bottomColor: UIColor(red: 0.90, green: 0.84, blue: 0.74, alpha: 1),
                   textColor: UIColor(red: 0.05, green: 0.10, blue: 0.28, alpha: 1),
                   accentColor: UIColor(red: 0.90, green: 0.20, blue: 0.16, alpha: 1)),
        CardDesign(id: "declined", name: "Declined Era",
                   headline: "DECLINED IS MY LOVE LANGUAGE",
                   subline: "try again? absolutely not",
                   topColor: UIColor(red: 0.10, green: 0.02, blue: 0.16, alpha: 1),
                   bottomColor: UIColor(red: 0.38, green: 0.05, blue: 0.42, alpha: 1),
                   textColor: .white,
                   accentColor: UIColor(red: 1.0, green: 0.35, blue: 0.75, alpha: 1)),
        CardDesign(id: "payday", name: "Payday Millionaire",
                   headline: "PAYDAY MILLIONAIRE (FOR 4 HOURS)",
                   subline: "rich in spirit, poor by Friday",
                   topColor: UIColor(red: 0.02, green: 0.35, blue: 0.22, alpha: 1),
                   bottomColor: UIColor(red: 0.05, green: 0.65, blue: 0.38, alpha: 1),
                   textColor: .white,
                   accentColor: UIColor(red: 1.0, green: 0.85, blue: 0.25, alpha: 1)),
        CardDesign(id: "midnight", name: "Midnight",
                   headline: "MIDNIGHT",
                   subline: "tap to pay, no questions asked",
                   topColor: UIColor(red: 0.03, green: 0.04, blue: 0.10, alpha: 1),
                   bottomColor: UIColor(red: 0.10, green: 0.14, blue: 0.32, alpha: 1),
                   textColor: .white,
                   accentColor: UIColor(red: 0.45, green: 0.70, blue: 1.0, alpha: 1)),
        CardDesign(id: "sunset", name: "Sunset",
                   headline: "GOLDEN HOUR",
                   subline: "spending like it's summer",
                   topColor: UIColor(red: 0.98, green: 0.45, blue: 0.25, alpha: 1),
                   bottomColor: UIColor(red: 0.72, green: 0.16, blue: 0.45, alpha: 1),
                   textColor: .white,
                   accentColor: UIColor(red: 1.0, green: 0.85, blue: 0.40, alpha: 1)),
        CardDesign(id: "mint", name: "Mint Fresh",
                   headline: "FRESH FUNDS",
                   subline: "new card, who dis?",
                   topColor: UIColor(red: 0.55, green: 0.95, blue: 0.82, alpha: 1),
                   bottomColor: UIColor(red: 0.15, green: 0.72, blue: 0.62, alpha: 1),
                   textColor: UIColor(red: 0.02, green: 0.25, blue: 0.22, alpha: 1),
                   accentColor: .white),
        CardDesign(id: "mono", name: "Mono",
                   headline: "LESS, BUT BETTER",
                   subline: "minimal card, maximal taps",
                   topColor: UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1),
                   bottomColor: UIColor(red: 0.78, green: 0.78, blue: 0.80, alpha: 1),
                   textColor: UIColor(red: 0.08, green: 0.08, blue: 0.10, alpha: 1),
                   accentColor: UIColor(red: 0.08, green: 0.08, blue: 0.10, alpha: 1)),
    ]
}

// MARK: - Skin packs

struct SkinPack: Codable, Identifiable {
    var id: String
    var name: String
    var createdAt: TimeInterval
    /// cardID -> base64 PNG (1536x969)
    var artworkByCardID: [String: String]
    /// cardID -> display name at save time
    var cardNames: [String: String]

    var createdDate: Date { Date(timeIntervalSince1970: createdAt) }
}

enum SkinPackStore {
    private static var directory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("CardFace/SkinPacks", isDirectory: true)
    }

    static func loadAll() -> [SkinPack] {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else {
            return []
        }
        var packs: [SkinPack] = []
        for file in files where file.pathExtension == "json" {
            if let data = try? Data(contentsOf: file),
               let pack = try? JSONDecoder().decode(SkinPack.self, from: data) {
                packs.append(pack)
            }
        }
        return packs.sorted { $0.createdAt > $1.createdAt }
    }

    @discardableResult
    static func save(_ pack: SkinPack) -> Bool {
        let fm = FileManager.default
        do {
            try fm.createDirectory(at: directory, withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(pack)
            try data.write(to: directory.appendingPathComponent(pack.id + ".json"), options: .atomic)
            return true
        } catch {
            FacetLog.shared.append("[packs] save failed: \(error.localizedDescription)")
            return false
        }
    }

    static func delete(_ pack: SkinPack) {
        try? FileManager.default.removeItem(at: directory.appendingPathComponent(pack.id + ".json"))
    }

    /// Snapshot the current artwork of every card into a new pack.
    static func snapshotCurrent(name: String, cards: [WalletCard]) -> SkinPack? {
        var artwork: [String: String] = [:]
        var names: [String: String] = [:]
        for card in cards {
            if let png = CardStore.shared.currentArtworkPNG(for: card) {
                artwork[card.id] = png.base64EncodedString()
                names[card.id] = card.displayName
            }
        }
        guard !artwork.isEmpty else { return nil }
        return SkinPack(id: UUID().uuidString, name: name,
                        createdAt: Date().timeIntervalSince1970,
                        artworkByCardID: artwork, cardNames: names)
    }

    /// A pack that puts one design on every card.
    static func pack(fromDesign design: CardDesign, cards: [WalletCard]) -> SkinPack? {
        guard let png = design.pngData() else { return nil }
        var artwork: [String: String] = [:]
        var names: [String: String] = [:]
        for card in cards {
            artwork[card.id] = png.base64EncodedString()
            names[card.id] = card.displayName
        }
        guard !artwork.isEmpty else { return nil }
        return SkinPack(id: UUID().uuidString, name: design.name,
                        createdAt: Date().timeIntervalSince1970,
                        artworkByCardID: artwork, cardNames: names)
    }
}

// MARK: - Gallery UI

struct CardGalleryView: View {
    /// When set, designs apply to this card; otherwise the user picks
    /// a card (or all cards) after tapping a design.
    var targetCardID: String? = nil

    @EnvironmentObject private var model: AppModel
    @State private var selected: CardDesign?

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(CardDesignGallery.designs) { design in
                    Button {
                        selected = design
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Image(uiImage: design.render())
                                .resizable()
                                .scaledToFill()
                                .aspectRatio(1536.0 / 969.0, contentMode: .fit)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                                )
                            Text(design.name)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
        .navigationTitle("Design Gallery")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selected) { design in
            DesignApplySheet(design: design, targetCardID: targetCardID)
                .environmentObject(model)
        }
        .overlay { if model.busy { BusyOverlay(title: model.busyTitle, log: model.log) } }
    }
}

private struct DesignApplySheet: View {
    let design: CardDesign
    var targetCardID: String?

    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var confirmAll = false
    @State private var savedAsPack = false

    private var targetCard: WalletCard? {
        guard let targetCardID else { return nil }
        return model.cards.first { $0.id == targetCardID }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Image(uiImage: design.render())
                        .resizable()
                        .scaledToFill()
                        .aspectRatio(1536.0 / 969.0, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                if let card = targetCard {
                    Section {
                        Button {
                            if let png = design.pngData() {
                                dismiss()
                                Task { await model.apply(pngData: png, to: card) }
                            }
                        } label: {
                            Label("Apply to \(card.displayName)", systemImage: "creditcard")
                        }
                        .disabled(model.busy)
                    }
                } else if !model.cards.isEmpty {
                    Section("Apply to a card") {
                        ForEach(model.cards) { card in
                            Button {
                                if let png = design.pngData() {
                                    dismiss()
                                    Task { await model.apply(pngData: png, to: card) }
                                }
                            } label: {
                                CardRowContent(card: card)
                            }
                            .disabled(model.busy)
                        }
                    }
                }

                Section {
                    Button {
                        confirmAll = true
                    } label: {
                        Label("Apply to all \(model.cards.count) cards", systemImage: "square.stack.3d.up")
                    }
                    .disabled(model.busy || model.cards.isEmpty)

                    Button {
                        if let pack = SkinPackStore.pack(fromDesign: design, cards: model.cards),
                           SkinPackStore.save(pack) {
                            savedAsPack = true
                        }
                    } label: {
                        Label(savedAsPack ? "Saved as skin pack" : "Save as skin pack",
                              systemImage: savedAsPack ? "checkmark.circle" : "archivebox")
                    }
                    .disabled(model.cards.isEmpty || savedAsPack)
                } footer: {
                    Text("Applying backs up each card's current artwork first, so you can restore it from the card's backup history.")
                }
            }
            .navigationTitle(design.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .confirmationDialog("Apply \(design.name) to all \(model.cards.count) cards?",
                                isPresented: $confirmAll, titleVisibility: .visible) {
                Button("Apply to all cards") {
                    if let png = design.pngData() {
                        let jobs = model.cards.map { (card: $0, png: png) }
                        dismiss()
                        Task { await model.applyBulk(jobs, title: "Applying \(design.name)…") }
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Each card's current artwork is backed up first.")
            }
        }
    }
}

// MARK: - Skin packs UI

struct SkinPacksView: View {
    @EnvironmentObject private var model: AppModel
    @State private var packs: [SkinPack] = []
    @State private var showSavePrompt = false
    @State private var newPackName = ""
    @State private var pendingApply: SkinPack?

    var body: some View {
        List {
            Section {
                Button {
                    newPackName = ""
                    showSavePrompt = true
                } label: {
                    Label("Save current cards as a pack", systemImage: "plus.circle")
                }
                .disabled(model.busy || model.cards.isEmpty)
            } footer: {
                Text("A pack remembers the artwork on each card right now. Apply it later to put that exact set back.")
            }

            if packs.isEmpty {
                Section {
                    Text("No skin packs yet.")
                        .foregroundStyle(.secondary)
                }
            } else {
                Section("Packs") {
                    ForEach(packs) { pack in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(pack.name).font(.body.weight(.medium))
                                Text("\(pack.artworkByCardID.count) card(s) · \(pack.createdDate, style: .date)")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Apply") { pendingApply = pack }
                                .disabled(model.busy)
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            SkinPackStore.delete(packs[index])
                        }
                        packs = SkinPackStore.loadAll()
                    }
                }
            }
        }
        .navigationTitle("Skin Packs")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { packs = SkinPackStore.loadAll() }
        .alert("Save skin pack", isPresented: $showSavePrompt) {
            TextField("Pack name", text: $newPackName)
            Button("Save") {
                let name = newPackName.trimmingCharacters(in: .whitespacesAndNewlines)
                let cards = model.cards
                Task {
                    let pack = await Task.detached(priority: .userInitiated) {
                        SkinPackStore.snapshotCurrent(name: name.isEmpty ? "My pack" : name, cards: cards)
                    }.value
                    if let pack, SkinPackStore.save(pack) {
                        packs = SkinPackStore.loadAll()
                    } else {
                        model.alertMessage = "Could not save the pack — no card artwork could be read."
                    }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Saves the current artwork of all \(model.cards.count) card(s).")
        }
        .confirmationDialog("Apply pack \(pendingApply?.name ?? "")?",
                            isPresented: Binding(
                                get: { pendingApply != nil },
                                set: { if !$0 { pendingApply = nil } }
                            ), titleVisibility: .visible) {
            Button("Apply pack") {
                if let pack = pendingApply {
                    pendingApply = nil
                    apply(pack)
                }
            }
            Button("Cancel", role: .cancel) { pendingApply = nil }
        } message: {
            Text("Cards in the pack get their saved artwork back. Current artwork is backed up first.")
        }
        .overlay { if model.busy { BusyOverlay(title: model.busyTitle, log: model.log) } }
        .background(
            Color.clear.alert(Brand.name, isPresented: Binding(
                get: { model.alertMessage != nil },
                set: { if !$0 { model.alertMessage = nil } }
            )) {
                Button(L("OK")) { model.alertMessage = nil }
            } message: {
                Text(model.alertMessage ?? "")
            }
        )
    }

    private func apply(_ pack: SkinPack) {
        var jobs: [(card: WalletCard, png: Data)] = []
        for card in model.cards {
            if let base64 = pack.artworkByCardID[card.id],
               let png = Data(base64Encoded: base64) {
                jobs.append((card: card, png: png))
            }
        }
        guard !jobs.isEmpty else {
            model.alertMessage = "None of the cards in this pack are in Wallet any more."
            return
        }
        Task { await model.applyBulk(jobs, title: "Applying \(pack.name)…") }
    }
}
