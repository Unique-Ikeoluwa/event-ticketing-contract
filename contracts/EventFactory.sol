// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./EventTicketNFT.sol";

contract EventFactory {

    struct EventDetails {
        address eventContract;
        string name;
        address organizer;
    }

    EventDetails[] public allEvents;

    mapping(address => address[]) public organizerEvents;

    event EventCreated(
        address indexed organizer,
        address indexed eventContract,
        string eventName
    );

    function createEvent(
        string memory _name,
        string memory _symbol,
        uint256 _maxSupply,
        uint256 _mintPrice
    ) external {

        EventTicketNFT newEvent = new EventTicketNFT(
            _name,
            _symbol,
            msg.sender,
            _maxSupply,
            _mintPrice
        );

        address deployedAddress = address(newEvent);

        allEvents.push(
            EventDetails({
                eventContract: deployedAddress,
                name: _name,
                organizer: msg.sender
            })
        );

        organizerEvents[msg.sender].push(deployedAddress);

        emit EventCreated(
            msg.sender,
            deployedAddress,
            _name
        );
    }

    function getAllEvents()
        external
        view
        returns(EventDetails[] memory)
    {
        return allEvents;
    }

    function getOrganizerEvents(address organizer)
        external
        view
        returns(address[] memory)
    {
        return organizerEvents[organizer];
    }
}