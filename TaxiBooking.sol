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

    event DriverRegistered(address driver); // adds a new registered driver
    event RideBooked(uint256 rideId, address passenger, address driver, uint256 fare); // adds a new booking and its fare
    event RideAccepted(uint256 rideId, address driver); // driver accepting a ride
    event RideCompleted(uint256 rideId, address driver, uint256 fare); // completed ride and the fare paid
    event RideCancelled(uint256 rideId, address passenger, uint256 refund); // cancelled ride and the refund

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
        emit DriverRegistered(_driver);

    }

     // books a ride with a registered driver and pays the fare
    function bookRide(address _driver) public payable {

        require(registeredDrivers[_driver], "Driver is not registered."); // blocks non-veriefied drivers to be selected
        require(msg.value > 0, "Fare must be more than 0"); // fare requirer
        require(msg.sender != _driver, "You can't be driver and passenger at the same time, please choose one."); // stop people from booking and paying themselves
        rides[rideCount] = Ride(msg.sender, _driver, msg.value, Status.Requested); // saves the ride with the fare set on the contract
        emit RideBooked(rideCount, msg.sender, _driver, msg.value); // records the booking in the event log
        rideCount++;

    }

     // lets the assigned driver accept the ride
    function acceptRide(uint256 _rideId) public {

        require(_rideId < rideCount, "Invalid ride ID."); // checks if the ride exists
        Ride storage ride = rides[_rideId]; // accesses the ride in storage
        require(msg.sender == ride.driver, "Only the assigned driver can accept this ride."); // blocks other drivers
        require(ride.status == Status.Requested, "This ride is not waiting for a driver."); // only a requested ride can be accepted
        ride.status = Status.Accepted; // moves the ride to Accepted
        emit RideAccepted(_rideId, msg.sender); // records the acceptance

    }

     // lets the assigned driver complete the ride and receive the fare
    function completeRide(uint256 _rideId) public {

        require(_rideId < rideCount, "Invalid ride ID."); // checks if the ride exists
        Ride storage ride = rides[_rideId]; // accesses the ride in storage
        require(msg.sender == ride.driver, "Only the assigned driver can complete this ride."); // blocks other drivers
        require(ride.status == Status.Accepted, "Ride has not been accepted."); // only an accepted ride can be completed
        ride.status = Status.Completed; // updates the status before sending Ether
        (bool sent, ) = payable(ride.driver).call{value: ride.fare}(""); // sends the fare to the driver and checks the result
        require(sent, "Payment to driver failed."); // reverts the completion if the payment fails
        emit RideCompleted(_rideId, ride.driver, ride.fare); // records the completion and payment

    }

     // lets the passenger cancel the ride before the driver accepts it
    function cancelRide(uint256 _rideId) public {

        require(_rideId < rideCount, "Invalid ride ID."); // checks if the ride exists
        Ride storage ride = rides[_rideId]; // accesses the ride in storage
        require(msg.sender == ride.passenger, "Only the passenger can cancel this ride"); // blocks other accounts
        require(ride.status == Status.Requested, "Ride can only be cancelled before the driver acceptss"); // only a requested ride can be cancelled
        ride.status = Status.Cancelled; // updates the status before sending Ether
        (bool sent, ) = payable(ride.passenger).call{value: ride.fare}(""); // refunds the full fare to the passenger and checks the result
        require(sent, "Refund failed."); // reverts the cancellation if the refund fails
        emit RideCancelled(_rideId, ride.passenger, ride.fare); // records the cancellation and refunds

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