// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract EventManager {
    struct Event {
        string name;
        address hypeman;
        uint256 date;
        uint256 maxTickets;
        uint256 pricePerTicket;
        uint256 ticketDeadline;
    }

    uint256 private eventCounter = 0;
    mapping(uint256 => Event) public events;
    mapping(uint256 => uint256) public ticketsSold;
    mapping(uint256 => uint256) public eventEarnings;

    event EventCreated(uint256 indexed eventId, string name, address indexed hypeman);
    event TicketSold(uint256 indexed eventId, address indexed buyer, uint256 quantity);
    event FundsWithdrawn(uint256 indexed eventId, address indexed hypeman, uint256 amount);

    function createEvent(string memory _name, uint256 _date, uint256 _maxTickets, uint256 _ticketDeadline, uint256 _pricePerTicket) external returns (uint256) {
        uint256 eventId = eventCounter;
        eventCounter++;

        events[eventId] = Event({
            name: _name,
            hypeman: msg.sender,
            date: _date,
            maxTickets: _maxTickets,
            ticketDeadline: _ticketDeadline,
            pricePerTicket: _pricePerTicket
        });
        emit EventCreated(eventId, _name, msg.sender);
        return eventId;
    }

    function buyTickets(uint256 _eventId, uint256 _quantity) external payable {
        require(block.timestamp <= events[_eventId].ticketDeadline, "Ticket deadline has passed");
        require(ticketsSold[_eventId] + _quantity <= events[_eventId].maxTickets, "no more tickets available");
        require(msg.value == _quantity * events[_eventId].pricePerTicket, "insuficient funds");

        ticketsSold[_eventId] += _quantity;
        eventEarnings[_eventId] += msg.value;
        emit TicketSold(_eventId, msg.sender, _quantity);
    }

    function withdrawFunds(uint256 _eventId) external {
        require(msg.sender == events[_eventId].hypeman, "Only hypeman can withdraw funds");
        uint256 amount = eventEarnings[_eventId];
        require(amount > 0, "No funds to withdraw");

        eventEarnings[_eventId] = 0;
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Withdrawal failed try again later");

        emit FundsWithdrawn(_eventId, msg.sender, amount);
    }

    function getAvailableTickets(uint256 _eventId) external view returns (uint256) {
        return events[_eventId].maxTickets - ticketsSold[_eventId];
    }
}
