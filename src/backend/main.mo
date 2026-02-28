import Time "mo:core/Time";
import Array "mo:core/Array";
import Map "mo:core/Map";
import Text "mo:core/Text";
import Order "mo:core/Order";
import Nat "mo:core/Nat";
import Int "mo:core/Int";
import Runtime "mo:core/Runtime";
import Principal "mo:core/Principal";

import MixinAuthorization "authorization/MixinAuthorization";
import AccessControl "authorization/access-control";

actor {
  var nextApplicationId = 1;

  public type PassportApplication = {
    id : Nat;
    owner : Principal;
    fullName : Text;
    dateOfBirth : Text;
    passportNumber : Text;
    nationality : Text;
    issueDate : Text;
    expiryDate : Text;
    placeOfBirth : Text;
    gender : Text;
    address : Text;
    submittedAt : Int;
    status : {
      #Pending;
      #Approved;
      #Rejected : Text;
    };
  };

  module PassportApplication {
    public func compare(a : PassportApplication, b : PassportApplication) : Order.Order {
      Nat.compare(a.id, b.id);
    };
  };

  let applications = Map.empty<Nat, PassportApplication>();
  let passportNumberIndex = Map.empty<Text, Nat>();

  // Initialize access control state
  let accessControlState = AccessControl.initState();
  include MixinAuthorization(accessControlState);

  // User profile management
  public type UserProfile = {
    name : Text;
  };

  let userProfiles = Map.empty<Principal, UserProfile>();

  public query ({ caller }) func getCallerUserProfile() : async ?UserProfile {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Runtime.trap("Unauthorized: Only users can access profiles");
    };
    userProfiles.get(caller);
  };

  public query ({ caller }) func getUserProfile(user : Principal) : async ?UserProfile {
    if (caller != user and not AccessControl.isAdmin(accessControlState, caller)) {
      Runtime.trap("Unauthorized: Can only view your own profile");
    };
    userProfiles.get(user);
  };

  public shared ({ caller }) func saveCallerUserProfile(profile : UserProfile) : async () {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Runtime.trap("Unauthorized: Only users can save profiles");
    };
    userProfiles.add(caller, profile);
  };

  public type ApplicationStats = {
    totalApplications : Nat;
    pendingCount : Nat;
    approvedCount : Nat;
    rejectedCount : Nat;
  };

  public shared ({ caller }) func submitApplication(
    fullName : Text,
    dateOfBirth : Text,
    passportNumber : Text,
    nationality : Text,
    issueDate : Text,
    expiryDate : Text,
    placeOfBirth : Text,
    gender : Text,
    address : Text,
  ) : async Nat {
    if (not (AccessControl.hasPermission(accessControlState, caller, #user))) {
      Runtime.trap("Unauthorized: Only users can submit applications");
    };

    let applicationId = nextApplicationId;
    nextApplicationId += 1;

    if (passportNumberIndex.containsKey(passportNumber)) {
      Runtime.trap("Passport number is already in use. Please verify your details.");
    };

    let application : PassportApplication = {
      id = applicationId;
      owner = caller;
      fullName;
      dateOfBirth;
      passportNumber;
      nationality;
      issueDate;
      expiryDate;
      placeOfBirth;
      gender;
      address;
      submittedAt = Time.now();
      status = #Pending;
    };

    applications.add(applicationId, application);
    passportNumberIndex.add(passportNumber, applicationId);
    applicationId;
  };

  public query ({ caller }) func getApplicationStatus(applicationId : Nat) : async PassportApplication {
    switch (applications.get(applicationId)) {
      case (null) { Runtime.trap("Application does not exist") };
      case (?application) {
        if (caller != application.owner and not AccessControl.isAdmin(accessControlState, caller)) {
          Runtime.trap("Unauthorized: Can only view your own applications");
        };
        application;
      };
    };
  };

  public query ({ caller }) func lookupByPassportNumber(passportNumber : Text) : async PassportApplication {
    switch (passportNumberIndex.get(passportNumber)) {
      case (null) { Runtime.trap("No application exists for this passport number.") };
      case (?applicationId) {
        switch (applications.get(applicationId)) {
          case (null) { Runtime.trap("No application exists for this passport number.") };
          case (?application) {
            if (caller != application.owner and not AccessControl.isAdmin(accessControlState, caller)) {
              Runtime.trap("Unauthorized: Can only view your own applications");
            };
            application;
          };
        };
      };
    };
  };

  public shared ({ caller }) func approveApplication(applicationId : Nat) : async () {
    if (not AccessControl.isAdmin(accessControlState, caller)) {
      Runtime.trap("Unauthorized: Only admins can perform this action");
    };

    switch (applications.get(applicationId)) {
      case (null) {
        Runtime.trap("Application does not exist");
      };
      case (?application) {
        let updatedApplication : PassportApplication = {
          application with
          status = #Approved
        };
        applications.add(applicationId, updatedApplication);
      };
    };
  };

  public shared ({ caller }) func rejectApplication(applicationId : Nat, reason : Text) : async () {
    if (not AccessControl.isAdmin(accessControlState, caller)) {
      Runtime.trap("Unauthorized: Only admins can perform this action");
    };

    switch (applications.get(applicationId)) {
      case (null) {
        Runtime.trap("Application does not exist");
      };
      case (?application) {
        let updatedApplication : PassportApplication = {
          application with
          status = #Rejected(reason);
        };
        applications.add(applicationId, updatedApplication);
      };
    };
  };

  public query ({ caller }) func getAllApplications() : async [PassportApplication] {
    if (not AccessControl.isAdmin(accessControlState, caller)) {
      Runtime.trap("Unauthorized: Only admins can perform this action");
    };
    applications.values().toArray().sort();
  };

  public query ({ caller }) func getApplicationById(applicationId : Nat) : async PassportApplication {
    if (not AccessControl.isAdmin(accessControlState, caller)) {
      Runtime.trap("Unauthorized: Only admins can perform this action");
    };

    switch (applications.get(applicationId)) {
      case (null) { Runtime.trap("Application does not exist") };
      case (?application) { application };
    };
  };

  public query ({ caller }) func getStats() : async ApplicationStats {
    var pending = 0;
    var approved = 0;
    var rejected = 0;

    for ((_, app) in applications.entries()) {
      switch (app.status) {
        case (#Pending) { pending += 1 };
        case (#Approved) { approved += 1 };
        case (#Rejected(_)) { rejected += 1 };
      };
    };

    {
      totalApplications = applications.size();
      pendingCount = pending;
      approvedCount = approved;
      rejectedCount = rejected;
    };
  };
};
