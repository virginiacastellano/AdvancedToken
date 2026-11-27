// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {AdvancedToken} from "../src/AdvancedToken.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IERC20Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";

contract AdvancedTokenTest is Test {
    AdvancedToken token;
    address owner = address(this);
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        token = new AdvancedToken("Advanced Token", "ADV", 1_000_000);
        token.transfer(alice, 1_000 ether);
    }

    function test_InitialSupply() public view {
        assertEq(token.totalSupply(), 1_000_000 ether);
        assertEq(token.balanceOf(owner), 999_000 ether);
        assertEq(token.owner(), owner);
    }

    // ----- Freeze -----

    function test_FrozenAccountCannotSend() public {
        token.freezeAccount(alice);
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(AdvancedToken.FrozenAccount.selector, alice));
        token.transfer(bob, 1 ether);
    }

    function test_FrozenAccountCannotReceive() public {
        token.freezeAccount(bob);
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(AdvancedToken.FrozenAccount.selector, bob));
        token.transfer(bob, 1 ether);
    }

    function test_FrozenAccountCannotBeSpentViaTransferFrom() public {
        vm.prank(alice);
        token.approve(bob, 10 ether);
        token.freezeAccount(alice);

        vm.prank(bob);
        vm.expectRevert(abi.encodeWithSelector(AdvancedToken.FrozenAccount.selector, alice));
        token.transferFrom(alice, bob, 10 ether);
    }

    function test_UnfreezeRestoresTransfers() public {
        token.freezeAccount(alice);
        token.unfreezeAccount(alice);
        vm.prank(alice);
        token.transfer(bob, 1 ether);
        assertEq(token.balanceOf(bob), 1 ether);
    }

    function test_RevertWhen_FreezeTwice() public {
        token.freezeAccount(alice);
        vm.expectRevert(abi.encodeWithSelector(AdvancedToken.AccountAlreadyFrozen.selector, alice));
        token.freezeAccount(alice);
    }

    function test_RevertWhen_NonOwnerFreezes() public {
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, alice));
        token.freezeAccount(bob);
    }

    // ----- Mint -----

    function test_OwnerCanMint() public {
        token.mint(bob, 50 ether);
        assertEq(token.balanceOf(bob), 50 ether);
        assertEq(token.totalSupply(), 1_000_050 ether);
    }

    function test_RevertWhen_NonOwnerMints() public {
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, alice));
        token.mint(alice, 1 ether);
    }

    // ----- Burn -----

    function test_HolderCanBurn() public {
        vm.prank(alice);
        token.burn(100 ether);
        assertEq(token.balanceOf(alice), 900 ether);
        assertEq(token.totalSupply(), 999_900 ether);
    }

    function test_RevertWhen_BurnMoreThanBalance() public {
        vm.prank(alice);
        vm.expectRevert(
            abi.encodeWithSelector(IERC20Errors.ERC20InsufficientBalance.selector, alice, 1_000 ether, 1_001 ether)
        );
        token.burn(1_001 ether);
    }

    function test_FrozenAccountCannotBurn() public {
        token.freezeAccount(alice);
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(AdvancedToken.FrozenAccount.selector, alice));
        token.burn(1 ether);
    }

    function testFuzz_Transfer(uint256 amount) public {
        amount = bound(amount, 0, 1_000 ether);
        vm.prank(alice);
        token.transfer(bob, amount);
        assertEq(token.balanceOf(bob), amount);
        assertEq(token.balanceOf(alice), 1_000 ether - amount);
    }
}
