//
//  ViewController.swift
//  homeWork6Exchange
//
//  Created by CHAOWEIHUA on 2025/8/1.
//

import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak var currentCurrencyLabel: UILabel!
    @IBOutlet weak var targetCurrencyLabel: UILabel!
    @IBOutlet weak var currentRateLabel: UILabel!
    @IBOutlet weak var currentCurrencyButton: UIButton!
    @IBOutlet weak var targetCurrencyButton: UIButton!
    @IBOutlet weak var amountTextField: UITextField!
    @IBOutlet weak var resultLabel: UILabel!
    
    let currencies = ["USD", "TWD", "JPY", "EUR", "GBP", "HKD", "SGD", "AUD", "CAD", "CNY"]
    var currentCurrency = "USD"
    var targetCurrency = "TWD"
    var exchangeRates: [String: Double] = [:]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchExchangeRates()
    }
    
    func setupUI() {
        currentCurrencyButton.setTitle(currentCurrency, for: .normal)
        targetCurrencyButton.setTitle(targetCurrency, for: .normal)
        
        currentCurrencyButton.layer.borderWidth = 1
        currentCurrencyButton.layer.borderColor = UIColor.systemBlue.cgColor
        currentCurrencyButton.layer.cornerRadius = 8
        
        targetCurrencyButton.layer.borderWidth = 1
        targetCurrencyButton.layer.borderColor = UIColor.systemBlue.cgColor
        targetCurrencyButton.layer.cornerRadius = 8
        
        amountTextField.placeholder = "請輸入金額"
        amountTextField.keyboardType = .decimalPad
        amountTextField.addTarget(self, action: #selector(amountChanged), for: .editingChanged)
        
        resultLabel.text = "換算結果將顯示在這裡"
        resultLabel.textColor = .systemGreen
        
        currentRateLabel.text = "載入中..."
        currentRateLabel.textColor = .systemBlue
    }
    
    @IBAction func currentCurrencyTapped(_ sender: UIButton) {
        showCurrencyPicker(isCurrentCurrency: true)
    }
    
    @IBAction func targetCurrencyTapped(_ sender: UIButton) {
        showCurrencyPicker(isCurrentCurrency: false)
    }
    
    func showCurrencyPicker(isCurrentCurrency: Bool) {
        let alertController = UIAlertController(title: "選擇貨幣", message: nil, preferredStyle: .actionSheet)
        
        for currency in currencies {
            let action = UIAlertAction(title: currency, style: .default) { _ in
                if isCurrentCurrency {
                    self.currentCurrency = currency
                    self.currentCurrencyButton.setTitle(currency, for: .normal)
                } else {
                    self.targetCurrency = currency
                    self.targetCurrencyButton.setTitle(currency, for: .normal)
                }
                self.updateCurrentRateDisplay()
                self.calculateExchange()
            }
            alertController.addAction(action)
        }
        
        let cancelAction = UIAlertAction(title: "取消", style: .cancel, handler: nil)
        alertController.addAction(cancelAction)
        
        if let popoverController = alertController.popoverPresentationController {
            popoverController.sourceView = isCurrentCurrency ? currentCurrencyButton : targetCurrencyButton
            popoverController.sourceRect = isCurrentCurrency ? currentCurrencyButton.bounds : targetCurrencyButton.bounds
        }
        
        present(alertController, animated: true, completion: nil)
    }
    
    @objc func amountChanged() {
        calculateExchange()
    }
    
    func updateCurrentRateDisplay() {
        if currentCurrency == targetCurrency {
            currentRateLabel.text = "1.0000"
            return
        }
        
        guard let currentRate = exchangeRates[currentCurrency],
              let targetRate = exchangeRates[targetCurrency] else {
            currentRateLabel.text = "載入中..."
            return
        }
        
        let rate = targetRate / currentRate
        currentRateLabel.text = String(format: "%.4f", rate)
    }
    
    func calculateExchange() {
        guard let amountText = amountTextField.text,
              let amount = Double(amountText),
              amount > 0 else {
            resultLabel.text = "請輸入有效金額"
            return
        }
        
        if currentCurrency == targetCurrency {
            resultLabel.text = String(format: "%.2f %@", amount, targetCurrency)
            return
        }
        
        guard let currentRate = exchangeRates[currentCurrency],
              let targetRate = exchangeRates[targetCurrency] else {
            resultLabel.text = "匯率載入中..."
            return
        }
        
        let result = (amount / currentRate) * targetRate
        resultLabel.text = String(format: "%.2f %@", result, targetCurrency)
    }
    
    func fetchExchangeRates() {
        guard let url = URL(string: "https://api.exchangerate-api.com/v4/latest/USD") else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, error == nil else {
                print("Error fetching exchange rates: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let rates = json["rates"] as? [String: Double] {
                    DispatchQueue.main.async {
                        self?.exchangeRates = rates
                        self?.exchangeRates["USD"] = 1.0
                        self?.updateCurrentRateDisplay()
                        self?.calculateExchange()
                    }
                }
            } catch {
                print("Error parsing JSON: \(error.localizedDescription)")
            }
        }.resume()
    }
}

#Preview {
    let storyboard = UIStoryboard(name: "Main", bundle: nil)
    return storyboard.instantiateInitialViewController()!
}
