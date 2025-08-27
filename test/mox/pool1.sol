interface IERC20 {
    function transferFrom(address from, address to, uint amount) external;
    function transfer(address to, uint amount) external;
    function balanceOf(address addr) external view returns(uint);
}

contract Pool1 {
    IERC20 token;
    error Pool1__NoSuccess();

    constructor(address _token) {
        token = IERC20(_token);
    }

    function sellToken(uint amount) external {
        token.transferFrom(msg.sender, address(this), amount);
        (bool success,) = (msg.sender).call{value: 0.011 ether * amount/10**18}("");
        if(!success) revert Pool1__NoSuccess();
    }
}