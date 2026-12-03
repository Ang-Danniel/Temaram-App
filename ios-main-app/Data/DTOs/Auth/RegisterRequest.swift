//
//  RegisterRequest.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//


struct RegisterRequest: Encodable {
    let name: String
    let email: String
    let password: String
}