//
//  ExchangePageViewController.swift
//  homeWork6Exchange
//
//  Created by CHAOWEIHUA on 2025/8/1.
//

import UIKit

class ExchangePageViewController: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var currentCurrencyLabel: UILabel!
    @IBOutlet weak var targetCurrencyLabel: UILabel!
    @IBOutlet weak var currentCurrencyButton: UIButton!
    @IBOutlet weak var targetCurrencyButton: UIButton!
    @IBOutlet weak var customRateSwitch: UISwitch!
    @IBOutlet weak var displayLabel: UILabel!
    @IBOutlet weak var customRateDisplayLabel: UILabel!
    @IBOutlet weak var customRateTextField: UITextField!
    @IBOutlet weak var resultLabel: UILabel!
    
    @IBOutlet var numberButtons: [UIButton]!
    @IBOutlet weak var clearButton: UIButton!
    @IBOutlet weak var decimalButton: UIButton!
    @IBOutlet weak var backspaceButton: UIButton!
    
    let currencies = ["USD", "TWD", "JPY", "EUR", "GBP", "HKD", "SGD", "AUD", "CAD", "CNY"]
    var currentCurrency = "USD"
    var targetCurrency = "TWD"
    var exchangeRates: [String: Double] = [:]
    
    var currentDisplay = "0"
    var hasDecimal = false
    
    enum InputMode {
        case amount
        case customRate
    }
    
    var currentInputMode: InputMode = .amount
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchExchangeRates()
    }
    
    func setupUI() {
        currentCurrencyButton.setTitle(currentCurrency, for: .normal)
        targetCurrencyButton.setTitle(targetCurrency, for: .normal)
        
        [currentCurrencyButton, targetCurrencyButton].forEach { button in
            button?.layer.borderWidth = 1
            button?.layer.borderColor = UIColor.systemBlue.cgColor
            button?.layer.cornerRadius = 8
        }
        
        numberButtons.forEach { button in
            button.layer.cornerRadius = 10
            button.backgroundColor = UIColor.systemGray5
            button.titleLabel?.font = UIFont.systemFont(ofSize: 24, weight: .medium)
        }
        
        clearButton.layer.cornerRadius = 10
        clearButton.backgroundColor = UIColor.systemOrange
        decimalButton.layer.cornerRadius = 10
        decimalButton.backgroundColor = UIColor.systemGray5
        backspaceButton.layer.cornerRadius = 10
        backspaceButton.backgroundColor = UIColor.systemRed
        
        displayLabel.text = currentDisplay
        customRateDisplayLabel.text = "當前匯率: 載入中..."
        customRateTextField.placeholder = "點擊輸入自訂匯率"
        customRateTextField.inputView = UIView()
        customRateTextField.inputAccessoryView = UIView()
        customRateTextField.delegate = self
        resultLabel.text = "0.00"
        
        displayLabel.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(displayLabelTapped))
        displayLabel.addGestureRecognizer(tapGesture)
        
        customRateSwitch.addTarget(self, action: #selector(switchChanged), for: .valueChanged)
        updateUIForSwitchState()
    }
    
    @IBAction func currentCurrencyTapped(_ sender: UIButton) {
        showCurrencyPicker(isCurrentCurrency: true)
    }
    
    @IBAction func targetCurrencyTapped(_ sender: UIButton) {
        showCurrencyPicker(isCurrentCurrency: false)
    }
    
    @objc func switchChanged() {
        updateUIForSwitchState()
        calculateExchange()
    }
    
    
    @objc func displayLabelTapped() {
        currentInputMode = .amount
        updateInputModeUI()
        customRateTextField.resignFirstResponder()
    }
    
    func updateUIForSwitchState() {
        let isCustomMode = customRateSwitch.isOn
        customRateTextField.isHidden = !isCustomMode
        
        if !isCustomMode {
            currentInputMode = .amount
        }
        
        updateInputModeUI()
        updateRateDisplay()
        hasDecimal = false
    }
    
    func updateInputModeUI() {
        displayLabel.layer.borderWidth = (currentInputMode == .amount) ? 2 : 0
        displayLabel.layer.borderColor = UIColor.systemBlue.cgColor
        displayLabel.layer.cornerRadius = 8
        
        customRateTextField.layer.borderWidth = (currentInputMode == .customRate && !customRateTextField.isHidden) ? 2 : 0
        customRateTextField.layer.borderColor = UIColor.systemBlue.cgColor
        
        if currentInputMode == .customRate && customRateTextField.isHidden {
            currentInputMode = .amount
            updateInputModeUI()
        }
    }
    
    @IBAction func numberButtonTapped(_ sender: UIButton) {
        let number = sender.tag
        inputNumber(String(number))
    }
    
    @IBAction func decimalButtonTapped(_ sender: UIButton) {
        inputDecimal()
    }
    
    @IBAction func clearButtonTapped(_ sender: UIButton) {
        clearInput()
    }
    
    @IBAction func backspaceButtonTapped(_ sender: UIButton) {
        backspaceInput()
    }
    
    func inputNumber(_ digit: String) {
        switch currentInputMode {
        case .amount:
            if currentDisplay == "0" {
                currentDisplay = digit
            } else {
                currentDisplay += digit
            }
            displayLabel.text = currentDisplay
            
        case .customRate:
            let currentText = customRateTextField.text ?? ""
            if currentText.isEmpty || currentText == "0" {
                customRateTextField.text = digit
            } else {
                customRateTextField.text = currentText + digit
            }
        }
        calculateExchange()
    }
    
    func inputDecimal() {
        switch currentInputMode {
        case .amount:
            if !currentDisplay.contains(".") {
                currentDisplay += "."
                displayLabel.text = currentDisplay
            }
            
        case .customRate:
            let currentText = customRateTextField.text ?? ""
            if !currentText.contains(".") {
                customRateTextField.text = currentText + "."
            }
        }
    }
    
    func clearInput() {
        switch currentInputMode {
        case .amount:
            currentDisplay = "0"
            displayLabel.text = currentDisplay
            
        case .customRate:
            customRateTextField.text = ""
        }
        hasDecimal = false
        calculateExchange()
    }
    
    func backspaceInput() {
        switch currentInputMode {
        case .amount:
            if currentDisplay.count > 1 {
                currentDisplay.removeLast()
                displayLabel.text = currentDisplay
            } else if currentDisplay != "0" {
                currentDisplay = "0"
                displayLabel.text = currentDisplay
            }
            
        case .customRate:
            guard var currentText = customRateTextField.text, !currentText.isEmpty else { return }
            currentText.removeLast()
            customRateTextField.text = currentText.isEmpty ? "" : currentText
        }
        calculateExchange()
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
    
    func updateRateDisplay() {
        if currentCurrency == targetCurrency {
            customRateDisplayLabel.text = "當前匯率: 1.0"
            return
        }
        
        if customRateSwitch.isOn {
            if let customRate = customRateTextField.text, !customRate.isEmpty, let rate = Double(customRate) {
                customRateDisplayLabel.text = String(format: "自訂匯率: %.4f", rate)
            } else {
                customRateDisplayLabel.text = "自訂匯率: 請輸入"
            }
        } else {
            if let currentRate = exchangeRates[currentCurrency],
               let targetRate = exchangeRates[targetCurrency] {
                let rate = targetRate / currentRate
                customRateDisplayLabel.text = String(format: "API匯率: %.4f", rate)
            } else {
                customRateDisplayLabel.text = "當前匯率: 載入中..."
            }
        }
    }
    
    func calculateExchange() {
        guard let amount = Double(currentDisplay), amount > 0 else {
            resultLabel.text = "0.00 \(targetCurrency)"
            return
        }
        
        if currentCurrency == targetCurrency {
            resultLabel.text = String(format: "%.2f %@", amount, targetCurrency)
            return
        }
        
        var result: Double = 0
        
        if customRateSwitch.isOn {
            guard let customRateText = customRateTextField.text,
                  let customRate = Double(customRateText), customRate > 0 else {
                resultLabel.text = "請輸入有效匯率"
                updateRateDisplay()
                return
            }
            result = amount * customRate
        } else {
            guard let currentRate = exchangeRates[currentCurrency],
                  let targetRate = exchangeRates[targetCurrency] else {
                resultLabel.text = "匯率載入中..."
                return
            }
            result = (amount / currentRate) * targetRate
        }
        
        resultLabel.text = String(format: "%.2f %@", result, targetCurrency)
        updateRateDisplay()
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
                        self?.updateRateDisplay()
                        self?.calculateExchange()
                    }
                }
            } catch {
                print("Error parsing JSON: \(error.localizedDescription)")
            }
        }.resume()
    }
    
    // MARK: - UITextFieldDelegate
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == customRateTextField {
            currentInputMode = .customRate
            updateInputModeUI()
            textField.resignFirstResponder()
            return false
        }
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return false
    }
}
