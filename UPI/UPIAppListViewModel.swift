//
//  UPIAppListViewModel.swift
//  UPI
//
//  Created by Debashish on 16/01/24.
//

import Foundation
import UIKit

struct UPIAppListViewModel: Decodable {
    var installedAppList: [UPIAppListViewDataModel] = []
    var upiApps: [String] = []
    var upiImageUrl: [URL] = []
    
    init() {
        checkUPIInstalledAppsInDevice()
    }
    
    mutating func checkUPIInstalledAppsInDevice() {
        var resourceFileDictionary: NSDictionary?
           
        //Load content of Info.plist into resourceFileDictionary dictionary
        if let path = Bundle.main.path(forResource: "Info", ofType: "plist") {
            resourceFileDictionary = NSDictionary(contentsOfFile: path)
        }
           
        if let resourceFileDictionaryContent = resourceFileDictionary {
            //Retrive the value from plist
            upiApps = resourceFileDictionaryContent.object(forKey: "LSApplicationQueriesSchemes")! as! [String]
        }
        
        let app = UIApplication.shared
        for i in upiApps {
            let appScheme = "\(i)://app"
            if app.canOpenURL(URL(string: appScheme)!) {
                installedAppList.append(createDataModel(appName: i))
            }
        }
    }
    
    func getAppIconURL(appName: String) -> URL? {
        let url = URL(string: "https://itunes.apple.com/search?term=\(appName)&entity=software&country=IN")!
        var icon: URL? = nil
        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else {
                return
            }
     
            do {
                let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
                if let results = json?["results"] as? [[String: Any]],
                   let iconURLString = results.first?["artworkUrl100"] as? String,
                   let iconURL = URL(string: iconURLString) {
                    icon = iconURL
                    return
                } else {
                    return
                }
            } catch {
                return
            }
        }.resume()
        return icon
    }
    
    func getAppName(itemName: String) -> String {
        if itemName.contains("paytm") {
            return "Paytm"
        } else if itemName.contains("phonepe") {
            return "PhonePe"
        } else if itemName.contains("gpay") {
            return "Google Pay"
        } else if itemName.contains("amazon") {
            return "Amazon"
        } else if itemName.contains("bhim") {
            return "Bhim"
        } else if itemName.contains("cred") {
            return "Cred"
        } else {
            return itemName.uppercased()
        }
    }
    
    func createDataModel(appName: String) -> UPIAppListViewDataModel {
        return UPIAppListViewDataModel(appname: appName)
    }
    
    // UPI Payment Intent Generator
    func generateUPIIntent(
        upiId: String,
        name: String,
        amount: String,
        transactionNote: String = "Payment"
    ) -> String {
        var components = URLComponents()
        components.scheme = "upi"
        components.path = "//pay"
        
        components.queryItems = [
            URLQueryItem(name: "pa", value: upiId),
            URLQueryItem(name: "pn", value: name),
            URLQueryItem(name: "am", value: amount),
            URLQueryItem(name: "tn", value: transactionNote),
            URLQueryItem(name: "cu", value: "INR")
        ]
        
        return components.url?.absoluteString ?? ""
    }
}

struct UPIAppListViewDataModel: Decodable, Hashable {
    var imageURL: UIImage? {
        return UIImage(named: appname)
    }
    var appname: String
    var appScheme: String {
        get {
            return "\(appname)://app"
        }
    }
    
    // Generate UPI payment URL for specific app
    func getUPIPaymentURL(upiId: String, name: String, amount: String, note: String) -> String {
        // For Google Pay, use specific URL format
        if appname.contains("gpay") {
            let encodedUpiId = upiId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? upiId
            let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name
            let encodedNote = note.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? note
            
            // Try multiple Google Pay URL formats
            // Format 1: Standard UPI deep link
            let upiUrl = "gpay://upi/pay?pa=\(encodedUpiId)&pn=\(encodedName)&am=\(amount)&tn=\(encodedNote)&cu=INR"
            
            return upiUrl
        }
        
        // For PhonePe
        if appname.contains("phonepe") {
            let encodedUpiId = upiId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? upiId
            let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name
            let encodedNote = note.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? note
            
            return "phonepe://pay?pa=\(encodedUpiId)&pn=\(encodedName)&am=\(amount)&tn=\(encodedNote)&cu=INR"
        }
        
        // For Paytm
        if appname.contains("paytm") {
            let encodedUpiId = upiId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? upiId
            let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name
            let encodedNote = note.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? note
            
            return "paytmmp://upi/pay?pa=\(encodedUpiId)&pn=\(encodedName)&am=\(amount)&tn=\(encodedNote)&cu=INR"
        }
        
        // Standard UPI format for other apps
        var components = URLComponents()
        components.scheme = "upi"
        components.path = "//pay"
        
        components.queryItems = [
            URLQueryItem(name: "pa", value: upiId),
            URLQueryItem(name: "pn", value: name),
            URLQueryItem(name: "am", value: amount),
            URLQueryItem(name: "tn", value: note),
            URLQueryItem(name: "cu", value: "INR")
        ]
        
        return components.url?.absoluteString ?? ""
    }
}
