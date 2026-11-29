//
//  CategorySelectViewModel.swift
//  yourkakebo
//
//  Created by hiroki hosokawa on 2026/08/17.
//

import Foundation
import Observation
import SwiftUI

@Observable
final class AddTransitionSheetViewModel {
    private let categoryService: CategoryService
    private let transitionService: TransitionService
    var categoriesData: [SelectTransitionCategoryData] = []
    
    let usedExpenseIds: [UUID]
    let usedIncomeIds: [UUID]
    
    var transitionPeriod: TransitionPeriod
    
    var amountInput: String?
    
    var typeCategories: [CategoryModel] = []
    
    var categoryInput: CategoryModel? = nil
    var editingCategory: CategoryModel? = nil
    var showCategorySheet: Bool = false
        
    init(categoryService: CategoryService, transitionService: TransitionService, usedExpenseIds: [UUID], usedIncomeIds: [UUID], transitionPeriod: TransitionPeriod) {
        self.categoryService = categoryService
        self.transitionService = transitionService
        self.usedExpenseIds = usedExpenseIds
        self.usedIncomeIds = usedIncomeIds
        self.transitionPeriod = transitionPeriod
    }
    
    func load(_ transitionPeriod: TransitionPeriod) throws {
        let categories = try categoryService.getAllCategoriesByTransitionType(transitionPeriod.type)
        
        /*
        let ids = transitionPeriod.type == .expense ? usedExpenseIds : usedIncomeIds
        
        categoriesData = categories.map { category in
            SelectTransitionCategoryData(
                category: category,
                isUsed: ids.contains(category.categoryId)
            )
        }
         */
        
        typeCategories = categories.filter{$0.transitionType == transitionPeriod.type}
    }
    
    func validateAndGetTransition() throws -> TransitionModel  {
        guard let amount = Int(amountInput ?? ""), amount >= 1 else {
           throw EditFixedTransitionError.invalidAmount
       }
        
        return TransitionModel(category: categoryInput, amount: amount, transitionType: transitionPeriod.type, transitionDate: transitionPeriod.date, createdAt: Date())
    }
}

struct SelectTransitionCategoryData: Identifiable {
    let id = UUID()
    
    let category: CategoryModel
    let isUsed: Bool
}
