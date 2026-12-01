
//
//  CategorySelectView.swift
//  yourkakebo
//
//  Created by hiroki hosokawa on 2026/08/17.
//

import SwiftUI
import SwiftData

struct AddTransitionSheet: View {
    @Environment(AppContainer.self)
    private var appContainer
    private var usedExpenseIds: [UUID]
    private var usedIncomeIds: [UUID]
    
    let onSave: (TransitionModel) -> Void
    
    private let transitionPeriod: TransitionPeriod
    
    init(usedExpenseIds: [UUID], usedIncomeIds: [UUID], transitionPeriod: TransitionPeriod, onSave: @escaping (TransitionModel) -> Void ) {
        self.usedExpenseIds = usedExpenseIds
        self.usedIncomeIds = usedIncomeIds
        self.transitionPeriod = transitionPeriod
        
        self.onSave = onSave
    }
    
    var body: some View {
        AddTransitionContentSheet(
            categoryService: appContainer.categoryService,
            transitionService: appContainer.transitionService,
            usedExpenseIds: self.usedExpenseIds,
            usedIncomeIds: self.usedIncomeIds,
            transitionPeriod: self.transitionPeriod,
            onSave: self.onSave
        )
    }
}

private struct AddTransitionContentSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    private let categoryService: CategoryService
    private let transitionService: TransitionService
    
    let onSave: (TransitionModel) -> Void
    
    @State private var viewModel: AddTransitionSheetViewModel
    
    @FocusState private var isFocused: Bool
    
    init(categoryService: CategoryService, transitionService: TransitionService,usedExpenseIds: [UUID], usedIncomeIds: [UUID], transitionPeriod: TransitionPeriod, onSave: @escaping (TransitionModel) -> Void) {
        self.categoryService = categoryService
        self.transitionService = transitionService
        
        self.onSave = onSave
        
        _viewModel = State(initialValue: AddTransitionSheetViewModel(categoryService: categoryService, transitionService: transitionService, usedExpenseIds: usedExpenseIds,usedIncomeIds:  usedIncomeIds, transitionPeriod: transitionPeriod ))
    }
    
    var body: some View {
        @Bindable var viewModel = viewModel
        
        ScrollView {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Picker(
                        "種類",
                        selection: Binding(
                            get: { viewModel.transitionPeriod.type },
                            set: { newType in
                                isFocused = false
                                
                                viewModel.transitionPeriod = TransitionPeriod(
                                    type: newType,
                                    date: viewModel.transitionPeriod.date
                                )
                            }
                        )
                    ) {
                        Text("支出")
                            .tag(TransitionType.expense)
                        
                        Text("収入")
                            .tag(TransitionType.income)
                    }
                    .pickerStyle(.segmented)
                }
                
                
                VStack {
                    HStack {
                        HStack {
                            Text("日付")
                                .font(.system(size: 16))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(formattedDate(viewModel.transitionPeriod.date))
                                .font(.system(size: 18, weight: .medium))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(uiColor: .systemGray6))
                        )
                    }
                    .padding(.vertical, 4)
                    .padding(.horizontal, 10)
                    Divider()
                        .padding(.horizontal, 12)
                    HStack {
                        TextField(
                            "金額",
                            text: Binding(
                                get: {
                                    viewModel.amountInput ?? ""
                                },
                                set: { newValue in
                                    let value = String(
                                        newValue
                                            .filter { $0.isNumber }
                                            .prefix(6)
                                    )
                                    viewModel.amountInput = value.isEmpty ? nil : value
                                }
                            )
                        )
                        .keyboardType(.numberPad)
                        .font(.system(size: 18))
                        .padding(.trailing, 16)
                        .focused($isFocused)
                        if isFocused && viewModel.amountInput != nil {
                            Button {
                                viewModel.amountInput = nil
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.trailing, 16)
                            .buttonStyle(.plain)
                        }
                        
                    }
                    .frame(height: 52)
                    .padding(.leading, 12)
                    
                    Divider()
                        .padding(.horizontal, 12)
                    
                    HStack {
                        Button {
                            if (isFocused) {
                                isFocused = false
                            }
                            viewModel.editingCategory = viewModel.categoryInput
                            viewModel.showCategorySheet = true
                        } label: {
                            HStack {
                                Text("カテゴリ")
                                    .font(.system(size: 16)).foregroundStyle(.black)
                                    .frame(width: 108, alignment: .leading)
                                Spacer()
                                Text(viewModel.categoryInput?.categoryName ?? "未選択")
                                    .font(.system(size: 16))
                                    .foregroundStyle(
                                        viewModel.categoryInput == nil
                                        ? Color(uiColor: .placeholderText)
                                        : Color.primary
                                    )
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                            }
                            .padding(.horizontal, 12)
                            .frame(height: 52)
                        }
                    }
                    
                }
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.container)
                )
                
            }
        }
        .padding(20)
        .toolbar{
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                SubmitButton {
                    save()
                }
            }
            ToolbarItem(placement: .principal) {
                VStack {
                    Text("その他のカテゴリ")
                }
            }
        }
        
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $viewModel.showCategorySheet) {
            NavigationStack {
                Picker(
                    "カテゴリ",
                    selection: Binding(
                        get: {
                            viewModel.editingCategory?.categoryId
                        },
                        set: { newCategoryId in
                            viewModel.editingCategory = viewModel.typeCategories.first {
                                $0.categoryId == newCategoryId
                            }
                        }
                    )
                ) {
                    Text("未設定")
                        .tag(nil as UUID?)
                    ForEach(viewModel.typeCategories,  id: \.categoryId) { category in
                        Text(category.categoryName)
                            .tag(Optional(category.categoryId))
                    }
                }
                .pickerStyle(.wheel)
                .navigationTitle("カテゴリ")
                .navigationBarTitleDisplayMode(.inline)
                
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            viewModel.showCategorySheet = false
                        } label: {
                            Image(systemName: "xmark")
                        }
                    }
                    
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            viewModel.categoryInput = viewModel.editingCategory
                            viewModel.showCategorySheet = false
                        } label: {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
            
            .presentationDetents([.medium])
        }
        .task(id: viewModel.transitionPeriod){
            do {
                try viewModel.load(viewModel.transitionPeriod)
            } catch {
                print("Ctegoryの読み込みに失敗しました: \(error)")
            }
        }
    }
    
    private func save() {
        do {
            let savedTransition = try viewModel.save()
            onSave(savedTransition)
            dismiss()
        } catch {
            print("収支保存に失敗しました: \(error)")
        }
    }
}

#Preview {
    PreviewContent()
}

@MainActor
private struct PreviewContent: View {
    
    private let container: ModelContainer
    private let appContainer: AppContainer
    
    init() {
        let container = try! ModelContainer(
            for:
                CategoryModel.self,
            TransitionModel.self,
            BudgetModel.self,
            FixedTransitionModel.self,
            configurations: ModelConfiguration(
                isStoredInMemoryOnly: true
            )
        )
        
        let context = container.mainContext
        
        PreviewSeeder.seed(
            context: context
        )
        
        self.container = container
        self.appContainer = AppContainer(
            modelContext: context
        )
    }
    
    var body: some View {
        NavigationStack {
            AddTransitionSheet(
                usedExpenseIds: [],
                usedIncomeIds: [],
                transitionPeriod: TransitionPeriod(type: .expense, date: Date()),
                onSave: {item in}
            )
            .background(Color.modalSheetBackground)
        }
        .modelContainer(container)
        .environment(appContainer)
    }
}

