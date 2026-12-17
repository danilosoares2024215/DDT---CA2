// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TaxiBooking { // defines the UrbanMove taxi booking contract.

    address public owner; // store UrbanMove as the oiwner
    uint256 public rideCount; // count rides and supply the next ride ID

    enum Status {Requested, Accepted, Completed, Cancelled} // List the possible states of a ride

    struct Ride { //details for one ride

        address passenger; // passenger who booked and paid
        address driver; //driver chosen for the ride
        uint256 fare; //fare in wei
        Status status; // ride status

    }

    mapping(address => bool) public registeredDrivers; // addresses of verified drivers
    mapping(uint256 => Ride) public rides; // searches rides by id

    modifier onlyOwner() {

        require(msg.sender == owner, "Only the owner can run this task."); // deny non-owners to execute owner restricted tasks

        _;
    }

    constructor() { 

        owner = msg.sender; // set the deployer as owner (UrbanMove on that case)

    }

     // sets only UrbanMove to be the only one allowed to register a driver
    function registerDriver(address _driver) public onlyOwner {

        registeredDrivers[_driver] = true;

    }

     // books a ride with a registered driver and pays the fare
    function bookRide(address _driver) public payable {

        require(registeredDrivers[_driver], "Driver is not registered."); // blocks non-veriefied drivers to be selected
        require(msg.value > 0, "Fare must be more than 0"); // fare requirer
        require(msg.sender != _driver, "You can't be driver and passenger at the same time, please choose one."); // stop people from booking and paying themselves
        rides[rideCount] = Ride(msg.sender, _driver, msg.value, Status.Requested); // saves the ride with the fare set on the contract
        rideCount++;

    }

    function getRide(uint256 _rideId) // ride search by its id
        public
        view

        // sets passenger, driver, fare and status
        returns (address passenger, address driver, uint256 fare, Status status) {

        require(_rideId < rideCount, "Invalid ride ID."); // checks if the ride exists
        Ride storage ride = rides[_rideId]; // reads the ride from the files
        return (ride.passenger, ride.driver, ride.fare, ride.status); // return its details

    }

}