interface IERC20 {
    function transferFrom(address from, address to, uint amount) external;
    function transfer(address to, uint amount) external;
    function balanceOf(address addr) external view returns(uint);
}

contract Pool2 {
    IERC20 token;

    constructor(address _token) {
        token = IERC20(_token);
    }

    function buyToken() external payable {
        token.transfer(msg.sender, msg.value*100);
    }
}