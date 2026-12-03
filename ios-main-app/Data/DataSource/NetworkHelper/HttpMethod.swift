//
//  HttpMethod.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

/// An enumeration defining the standard HTTP methods (verbs) used for RESTful API communication.
///
/// These values represent the intent of the network request and are injected into the `URLRequest.httpMethod` property.
enum HttpMethod: String {
    
    /// The `GET` method requests a representation of the specified resource. Requests using GET should only retrieve data.
    ///
    /// **Use Case:**
    /// Fetching a list of users, retrieving profile details, or downloading an image. It does not include an HTTP body.
    case get = "GET"
    
    /// The `POST` method is used to submit an entity to the specified resource, often causing a change in state or side effects on the server.
    ///
    /// **Use Case:**
    /// Creating a new user account, submitting a form, or uploading a file. This method typically requires a JSON payload in the HTTP body.
    case post = "POST"
    
    /// The `PUT` method replaces all current representations of the target resource with the request payload.
    ///
    /// **Use Case:**
    /// Completely overriding an existing user's profile data. If you send a PUT request, you are expected to send the *entire* object, not just the fields you want to change.
    case put = "PUT"
    
    /// The `PATCH` method is used to apply partial modifications to a resource.
    ///
    /// **Use Case:**
    /// Updating only specific fields of a resource, such as changing just a user's phone number or changing an order status, without needing to send the entire object payload back to the server.
    case patch = "PATCH"
    
    /// The `DELETE` method deletes the specified resource.
    ///
    /// **Use Case:**
    /// Removing a specific item from a database, such as deleting a post, logging out (deleting a session), or removing an item from a cart. Usually does not require a body.
    case delete = "DELETE"
}
