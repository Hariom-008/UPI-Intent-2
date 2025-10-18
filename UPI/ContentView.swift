import Foundation
import UIKit
import SwiftUI

struct ContentView: View {
    var viewModel = UPIAppListViewModel()
    
    // UPI Payment Details
    let upiId = "hariomkhandwa7@oksbi"
    let payeeName = "Hariom"
    let amount = "1"
    let transactionNote = "Test Payment"
    
    var body: some View {
        VStack{
            Spacer()
            
            // Payment Details Display
            VStack(spacing: 10) {
                Text("UPI Payment Test")
                    .font(.title)
                    .bold()
                
                Text("Amount: ₹\(amount)")
                    .font(.title2)
                    .foregroundColor(.green)
                
                Text("Pay to: \(upiId)")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding()
            
            Text("Select the Installed UPI Apps to continue with payment")
                .bold()
                .padding(.all)
            
            ScrollView(.horizontal) {
                HStack {
                    ForEach(viewModel.installedAppList, id: \.self) { app in
                        AppView(
                            model: app,
                            upiId: upiId,
                            payeeName: payeeName,
                            amount: amount,
                            note: transactionNote
                        )
                        .padding(.all)
                    }
                }
            }
            Spacer()
        }
    }
}

struct AppView: View {
    var model: UPIAppListViewDataModel
    var upiId: String
    var payeeName: String
    var amount: String
    var note: String
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(lineWidth: 3)
                .foregroundColor(.green)
            VStack {
                Image(uiImage: model.imageURL ?? UIImage(named: "defaultUPI")!)
                    .resizable()
                    .frame(width: 70, height: 70)
                    .padding()
                Text(model.appname)
                    .font(.title3)
                    .textCase(.uppercase)
                    .bold()
                    .foregroundColor(.blue)
            }
        }
        .frame(width: 150, height: 150, alignment: .center)
        .onTapGesture {
            initiateUPIPayment()
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Payment Status"),
                message: Text(alertMessage),
                dismissButton: .default(Text("OK"))
            )
        }
    }
    
    func initiateUPIPayment() {
        // Generate UPI payment URL
        let paymentURLString = model.getUPIPaymentURL(
            upiId: upiId,
            name: payeeName,
            amount: amount,
            note: note
        )
        
        print("🔥 UPI Payment URL: \(paymentURLString)")
        
        guard let url = URL(string: paymentURLString) else {
            alertMessage = "Invalid payment URL"
            showAlert = true
            print("❌ Invalid URL created")
            return
        }
        
        // Check if URL can be opened
        let canOpen = UIApplication.shared.canOpenURL(url)
        print("✅ Can open URL: \(canOpen)")
        
        if canOpen {
            // Open the UPI app
            UIApplication.shared.open(url, options: [:]) { success in
                if success {
                    print("✅ Successfully opened \(model.appname)")
                } else {
                    print("❌ Failed to open \(model.appname)")
                    DispatchQueue.main.async {
                        alertMessage = "Failed to open \(model.appname). Please check if the app is installed."
                        showAlert = true
                    }
                }
            }
        } else {
            print("❌ Cannot open URL - App might not support this URL scheme")
            alertMessage = "Cannot open \(model.appname). URL scheme not supported."
            showAlert = true
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
