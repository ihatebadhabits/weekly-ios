import SwiftUI

struct ListsView: View {
    @EnvironmentObject private var store: Store

    @State private var addingWish = false
    @State private var addingIdea = false
    @State private var wishTitle = ""
    @State private var ideaTitle = ""

    private var openWishes: [Wish] { store.data.wishes.filter { $0.status == "open" } }
    private var doneWishes: [Wish] { store.data.wishes.filter { $0.status == "done" } }
    private var ideas: [Idea] {
        store.data.ideas.sorted { ($0.pinned ? 1 : 0) > ($1.pinned ? 1 : 0) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Хотелки") {
                    if openWishes.isEmpty {
                        Text("Пока пусто").foregroundStyle(.secondary)
                    }
                    ForEach(openWishes) { wish in
                        Button {
                            store.toggleWish(id: wish.id)
                        } label: {
                            HStack {
                                Image(systemName: "circle")
                                    .foregroundStyle(Color.accentColor)
                                Text(wish.title)
                                Spacer()
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .swipeActions {
                            Button(role: .destructive) {
                                store.deleteWish(id: wish.id)
                            } label: {
                                Label("Удалить", systemImage: "trash")
                            }
                        }
                    }
                    Button {
                        addingWish = true
                    } label: {
                        Label("Добавить хотелку", systemImage: "plus")
                    }
                }

                if !doneWishes.isEmpty {
                    Section("Получено") {
                        ForEach(doneWishes) { wish in
                            Button {
                                store.toggleWish(id: wish.id)
                            } label: {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                    Text(wish.title)
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section("Идеи") {
                    if ideas.isEmpty {
                        Text("Пока пусто").foregroundStyle(.secondary)
                    }
                    ForEach(ideas) { idea in
                        HStack {
                            Button {
                                store.togglePin(id: idea.id)
                            } label: {
                                Image(systemName: idea.pinned ? "star.fill" : "star")
                                    .foregroundStyle(idea.pinned ? Color.accentColor : Color.secondary)
                            }
                            .buttonStyle(.plain)
                            Text(idea.title)
                            Spacer()
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                store.deleteIdea(id: idea.id)
                            } label: {
                                Label("Удалить", systemImage: "trash")
                            }
                        }
                    }
                    Button {
                        addingIdea = true
                    } label: {
                        Label("Добавить идею", systemImage: "plus")
                    }
                }
            }
            .navigationTitle("Хотелки и идеи")
            .alert("Новая хотелка", isPresented: $addingWish) {
                TextField("Например: новые наушники", text: $wishTitle)
                Button("Добавить") {
                    store.addWish(title: wishTitle)
                    wishTitle = ""
                }
                Button("Отмена", role: .cancel) { wishTitle = "" }
            }
            .alert("Новая идея", isPresented: $addingIdea) {
                TextField("Мысль, задумка, проект", text: $ideaTitle)
                Button("Добавить") {
                    store.addIdea(title: ideaTitle)
                    ideaTitle = ""
                }
                Button("Отмена", role: .cancel) { ideaTitle = "" }
            }
        }
    }
}
