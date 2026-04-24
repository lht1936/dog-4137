import SwiftUI

struct ContentView: View {
    @StateObject private var taxCalculator = TaxCalculator()
    @State private var showingDeductions = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    inputSection
                    deductionsSection
                    calculateButton
                    if taxCalculator.result != nil {
                        resultsSection
                    }
                }
                .padding()
            }
            .navigationTitle("个人所得税计算器")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("基本信息")
                .font(.headline)
                .fontWeight(.bold)
            
            VStack(alignment: .leading, spacing: 5) {
                Text("税前月收入（元）")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                TextField("请输入税前月收入", value: $taxCalculator.input.salary, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.vertical, 5)
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text("社保个人缴纳部分（元）")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                TextField("请输入社保金额", value: $taxCalculator.input.socialSecurity, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.vertical, 5)
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text("住房公积金个人缴纳部分（元）")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                TextField("请输入住房公积金金额", value: $taxCalculator.input.housingFund, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.vertical, 5)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
    
    private var deductionsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Button(action: {
                withAnimation {
                    showingDeductions.toggle()
                }
            }) {
                HStack {
                    Text("专项附加扣除")
                        .font(.headline)
                        .fontWeight(.bold)
                    Spacer()
                    Image(systemName: showingDeductions ? "chevron.up" : "chevron.down")
                        .foregroundColor(.blue)
                }
            }
            
            if showingDeductions {
                VStack(alignment: .leading, spacing: 10) {
                    deductionInputField(
                        title: "子女教育",
                        value: $taxCalculator.input.specialDeductions.childrenEducation,
                        placeholder: "每个子女每月1000元"
                    )
                    
                    deductionInputField(
                        title: "继续教育",
                        value: $taxCalculator.input.specialDeductions.continuingEducation,
                        placeholder: "学历教育每月400元/职业资格3600元/年"
                    )
                    
                    deductionInputField(
                        title: "大病医疗",
                        value: $taxCalculator.input.specialDeductions.seriousMedical,
                        placeholder: "每年扣除医保报销后个人负担超15000元部分"
                    )
                    
                    deductionInputField(
                        title: "住房贷款利息",
                        value: $taxCalculator.input.specialDeductions.housingLoanInterest,
                        placeholder: "每月1000元（首套住房）"
                    )
                    
                    deductionInputField(
                        title: "住房租金",
                        value: $taxCalculator.input.specialDeductions.housingRent,
                        placeholder: "根据城市不同，每月800-1500元"
                    )
                    
                    deductionInputField(
                        title: "赡养老人",
                        value: $taxCalculator.input.specialDeductions.supportingElderly,
                        placeholder: "独生子女每月2000元，非独生子女分摊"
                    )
                    
                    HStack {
                        Text("专项附加扣除合计：")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Spacer()
                        Text(String(format: "%.2f 元", taxCalculator.input.specialDeductions.total))
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                    .padding(.top, 10)
                }
                .transition(.opacity)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
    
    private func deductionInputField(title: String, value: Binding<Double>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            TextField(placeholder, value: value, format: .number)
                .keyboardType(.decimalPad)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .font(.body)
        }
    }
    
    private var calculateButton: some View {
        Button(action: {
            taxCalculator.calculate()
            hideKeyboard()
        }) {
            Text("计算")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.7)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(10)
        }
        .padding(.top, 10)
    }
    
    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("计算结果")
                .font(.headline)
                .fontWeight(.bold)
            
            if let result = taxCalculator.result {
                VStack(alignment: .center, spacing: 10) {
                    Text("税后月收入")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(String(format: "%.2f", result.afterTaxIncome))
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.green)
                    Text("元")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.green.opacity(0.1))
                )
                
                VStack(alignment: .leading, spacing: 10) {
                    resultRow(title: "税前收入", value: taxCalculator.input.salary, color: .primary)
                    resultRow(title: "社保公积金", value: taxCalculator.input.socialSecurity + taxCalculator.input.housingFund, color: .secondary)
                    resultRow(title: "基本减除费用", value: 5000, color: .secondary)
                    resultRow(title: "专项附加扣除", value: taxCalculator.input.specialDeductions.total, color: .secondary)
                    
                    Divider()
                    
                    resultRow(title: "应纳税所得额", value: result.taxableIncome, color: .primary, isBold: true)
                    resultRow(title: "适用税率", value: result.taxRate * 100, suffix: "%", color: .primary)
                    resultRow(title: "速算扣除数", value: result.quickDeduction, color: .primary)
                    
                    Divider()
                    
                    resultRow(title: "应缴税额", value: result.taxAmount, color: .red, isBold: true)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(10)
        .shadow(radius: 2)
    }
    
    private func resultRow(title: String, value: Double, suffix: String = "元", color: Color, isBold: Bool = false) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(color)
            Spacer()
            Text(String(format: "%.2f%@", value, suffix))
                .font(.subheadline)
                .fontWeight(isBold ? .bold : .regular)
                .foregroundColor(color)
        }
    }
}

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
