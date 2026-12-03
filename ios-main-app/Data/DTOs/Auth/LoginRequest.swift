//
//  LoginRequest.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//


struct LoginRequest: Encodable {
    let email: String
    let password: String
}


struct AppleLoginRequest: Encodable {
    let token: String
    let username: String?
    let email: String?
}
