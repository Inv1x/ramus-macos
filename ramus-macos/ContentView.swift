//
//  ContentView.swift
//  ramus-macos
//
//  Created by Inv1x on 21.09.2025.
//

import SwiftUI
import SwiftData
import RamusDomainKit

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [Item]

    private let sampleProject = RamusProject(
        metadata: ProjectMetadata(
            applicationName: "Ramus",
            applicationVersion: "2.0.2"
        ),
        qualifiers: [
            Qualifier(id: 1, name: "Example Qualifier")
        ]
    )

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(items) { item in
                    NavigationLink {
                        Text("Item at \(item.timestamp, format: Date.FormatStyle(date: .numeric, time: .standard))")
                    } label: {
                        Text(item.timestamp, format: Date.FormatStyle(date: .numeric, time: .standard))
                    }
                }
                .onDelete(perform: deleteItems)
                Section("Domain Preview") {
                    Text("Project: \(sampleProject.metadata.applicationName)")
                    Text("Version: \(sampleProject.metadata.applicationVersion)")
                    Text("Qualifiers: \(sampleProject.qualifiers.count)")
                }
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 200)
            .toolbar {
                ToolbarItem {
                    Button(action: addItem) {
                        Label("Add Item", systemImage: "plus")
                    }
                }
            }
        } detail: {
            Text("Select an item")
        }
    }

    private func addItem() {
        withAnimation {
            let newItem = Item(timestamp: Date())
            modelContext.insert(newItem)
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
