import SwiftUI

/// A rule in a desktop's list: either one app, or a pattern (a regular expression).
struct RuleRow: View {
    let rule: AssignmentRule
    let editor: AssignmentEditor

    var body: some View {
        HStack(alignment: .top) {
            switch rule.kind {
            case .application: ApplicationRuleContent(rule: rule)
            case .pattern: PatternRuleContent(rule: rule, editor: editor)
            }
            Spacer()
            let name = rule.displayName.isEmpty ? "pattern" : rule.displayName
            Button("Remove \(name)", systemImage: "minus.circle.fill") {
                editor.delete(rule)
            }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
        }
    }
}

/// An app rule: its real icon, name and bundle identifier.
private struct ApplicationRuleContent: View {
    let rule: AssignmentRule

    @Environment(AppCatalogModel.self) private var catalog

    var body: some View {
        let app = catalog.app(bundleID: rule.value)
        HStack {
            AppIconView(bundleURL: app?.url, size: 22)
            VStack(alignment: .leading) {
                Text(app?.name ?? rule.displayName)
                Text(rule.value).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

/// A regex rule: the editable pattern and the installed apps it currently matches.
private struct PatternRuleContent: View {
    @Bindable var rule: AssignmentRule
    let editor: AssignmentEditor

    @Environment(AppCatalogModel.self) private var catalog

    var body: some View {
        let regex = try? NSRegularExpression(pattern: rule.value, options: [.caseInsensitive])
        HStack(alignment: .top) {
            Image(systemName: "curlybraces")
                .frame(width: 22, height: 22)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 6) {
                TextField("Pattern", text: $rule.value, prompt: Text("com\\.adobe\\..*"))
                    .font(.body.monospaced())
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .onSubmit(editor.save)
                if regex == nil && !rule.value.isEmpty {
                    Text("Not a valid pattern").font(.caption).foregroundStyle(.red).textSelection(.enabled)
                } else if let regex {
                    MatchedAppsGrid(apps: catalog.apps.filter { matches(regex, $0) })
                }
            }
        }
        .onDisappear(perform: editor.save)
    }

    private func matches(_ regex: NSRegularExpression, _ app: InstalledApp) -> Bool {
        AssignmentResolver.matches(regex, app.bundleID) || AssignmentResolver.matches(regex, app.name)
    }
}

/// Icons of the apps a pattern matches; hover for the name.
private struct MatchedAppsGrid: View {
    let apps: [InstalledApp]

    var body: some View {
        if apps.isEmpty {
            Text("Matches no installed apps").font(.caption).foregroundStyle(.secondary)
        } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 22, maximum: 22), spacing: 4)], alignment: .leading) {
                ForEach(apps.prefix(80)) { app in
                    AppIconView(bundleURL: app.url, size: 20).help(app.name)
                }
            }
        }
    }
}
