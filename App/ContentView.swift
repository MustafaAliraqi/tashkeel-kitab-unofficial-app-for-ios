import SwiftUI
import UIKit

struct ContentView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var text = ""
    @State private var copied = false
    @State private var showSettings = false

    private var result: String {
        TashkeelService.diacritize(text, mode: settings.mode)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    modePicker
                    editorCard
                    resultCard
                    privacyCard
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("تشكيل كتاب")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                NavigationStack {
                    SettingsView()
                        .environmentObject(settings)
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("حوّل النص العربي إلى نص مشكول")
                .font(.title2.bold())
            Text("يعالج النص على جهازك ولا يُرسل إلى أي خادم.")
                .foregroundStyle(.secondary)
        }
    }

    private var modePicker: some View {
        Picker("الوضع", selection: $settings.mode) {
            ForEach(TashkeelMode.allCases) { mode in
                Text(mode.title).tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }

    private var editorCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("النص غير المنقوط").font(.headline)
            TextEditor(text: $text)
                .font(.title3)
                .frame(minHeight: 150)
                .scrollContentBackground(.hidden)
                .padding(10)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private var resultCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("النتيجة").font(.headline)
                Spacer()
                Button {
                    UIPasteboard.general.string = result
                    copied = true
                } label: {
                    Label(copied ? "تم النسخ" : "نسخ", systemImage: copied ? "checkmark" : "doc.on.doc")
                }
                .disabled(result.isEmpty)
            }

            Text(result.isEmpty ? "ستظهر النتيجة هنا" : result)
                .font(.title3)
                .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                .padding(12)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private var privacyCard: some View {
        Label("معالجة محلية بالكامل", systemImage: "lock.shield")
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }
}

private struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("إعدادات التشكيل") {
                Picker("الوضع", selection: $settings.mode) {
                    ForEach(TashkeelMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
            }

            Section("لوحة المفاتيح") {
                Text("فعّل لوحة المفاتيح من إعدادات iOS:")
                Button("فتح إعدادات لوحة المفاتيح") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }

            Section("ملاحظة") {
                Text("هذا المشروع تجريبي ولا يضمن صحة نحوية أو قرآنية كاملة.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("الإعدادات")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("تم") { dismiss() }
            }
        }
    }
}
