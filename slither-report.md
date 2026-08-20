'forge clean' running (wd: /workspaces/2025-06-snowman-merkle-airdrop)
'forge config --json' running
'forge build --build-info --deny never --skip ./test/** ./script/** --force' running (wd: /workspaces/2025-06-snowman-merkle-airdrop)
**THIS CHECKLIST IS NOT COMPLETE**. Use `--show-ignored-findings` to show all the results.
Summary
 - [arbitrary-send-erc20](#arbitrary-send-erc20) (1 results) (High)
 - [unchecked-transfer](#unchecked-transfer) (1 results) (High)
 - [incorrect-equality](#incorrect-equality) (2 results) (Medium)
 - [reentrancy-no-eth](#reentrancy-no-eth) (1 results) (Medium)
 - [unused-return](#unused-return) (1 results) (Medium)
 - [reentrancy-events](#reentrancy-events) (1 results) (Low)
 - [timestamp](#timestamp) (1 results) (Low)
 - [pragma](#pragma) (1 results) (Informational)
 - [costly-loop](#costly-loop) (1 results) (Informational)
 - [low-level-calls](#low-level-calls) (1 results) (Informational)
 - [naming-convention](#naming-convention) (5 results) (Informational)
 - [unindexed-event-address](#unindexed-event-address) (1 results) (Informational)
 - [unused-state](#unused-state) (1 results) (Informational)
 - [immutable-states](#immutable-states) (2 results) (Optimization)
## arbitrary-send-erc20
Impact: High
Confidence: High
 - [ ] ID-0
[SnowmanAirdrop.claimSnowman(address,bytes32[],uint8,bytes32,bytes32)](src/SnowmanAirdrop.sol#L71-L110) uses arbitrary from in transferFrom: [i_snow.safeTransferFrom(receiver,address(this),amount)](src/SnowmanAirdrop.sol#L100)

src/SnowmanAirdrop.sol#L71-L110


## unchecked-transfer
Impact: High
Confidence: Medium
 - [ ] ID-1
[Snow.collectFee()](src/Snow.sol#L118-L124) ignores return value by [i_weth.transfer(s_collector,collection)](src/Snow.sol#L120)

src/Snow.sol#L118-L124


## incorrect-equality
Impact: Medium
Confidence: High
 - [ ] ID-2
[SnowmanAirdrop.getMessageHash(address)](src/SnowmanAirdrop.sol#L123-L133) uses a dangerous strict equality:
	- [i_snow.balanceOf(receiver) == 0](src/SnowmanAirdrop.sol#L124)

src/SnowmanAirdrop.sol#L123-L133


 - [ ] ID-3
[SnowmanAirdrop.claimSnowman(address,bytes32[],uint8,bytes32,bytes32)](src/SnowmanAirdrop.sol#L71-L110) uses a dangerous strict equality:
	- [i_snow.balanceOf(receiver) == 0](src/SnowmanAirdrop.sol#L78)

src/SnowmanAirdrop.sol#L71-L110


## reentrancy-no-eth
Impact: Medium
Confidence: Medium
 - [ ] ID-4
Reentrancy in [Snowman.mintSnowman(address,uint256)](src/Snowman.sol#L43-L51):
	External calls:
	- [_safeMint(receiver,s_TokenCounter)](src/Snowman.sol#L45)
		- [retval = IERC721Receiver(to).onERC721Received(operator,from,tokenId,data)](lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol#L33-L47)
		- [ERC721Utils.checkOnERC721Received(_msgSender(),address(0),to,tokenId,data)](lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol#L289)
	State variables written after the call(s):
	- [s_TokenCounter ++](src/Snowman.sol#L49)
	[Snowman.s_TokenCounter](src/Snowman.sol#L23) can be used in cross function reentrancies:
	- [Snowman.constructor(string)](src/Snowman.sol#L31-L34)
	- [Snowman.getTokenCounter()](src/Snowman.sol#L83-L85)
	- [Snowman.mintSnowman(address,uint256)](src/Snowman.sol#L43-L51)

src/Snowman.sol#L43-L51


## unused-return
Impact: Medium
Confidence: Medium
 - [ ] ID-5
[SnowmanAirdrop._isValidSignature(address,bytes32,uint8,bytes32,bytes32)](src/SnowmanAirdrop.sol#L113-L120) ignores return value by [(actualSigner,None,None) = ECDSA.tryRecover(digest,v,r,s)](src/SnowmanAirdrop.sol#L118)

src/SnowmanAirdrop.sol#L113-L120


## reentrancy-events
Impact: Low
Confidence: Medium
 - [ ] ID-6
Reentrancy in [Snowman.mintSnowman(address,uint256)](src/Snowman.sol#L43-L51):
	External calls:
	- [_safeMint(receiver,s_TokenCounter)](src/Snowman.sol#L45)
		- [retval = IERC721Receiver(to).onERC721Received(operator,from,tokenId,data)](lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol#L33-L47)
		- [ERC721Utils.checkOnERC721Received(_msgSender(),address(0),to,tokenId,data)](lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol#L289)
	Event emitted after the call(s):
	- [SnowmanMinted(receiver,s_TokenCounter)](src/Snowman.sol#L47)

src/Snowman.sol#L43-L51


## timestamp
Impact: Low
Confidence: Medium
 - [ ] ID-7
[Snow.earnSnow()](src/Snow.sol#L108-L115) uses timestamp for comparisons
	Dangerous comparisons:
	- [s_earnTimer != 0 && block.timestamp < (s_earnTimer + 604800)](src/Snow.sol#L109)

src/Snow.sol#L108-L115


## pragma
Impact: Informational
Confidence: High
 - [ ] ID-8
6 different versions of Solidity are used:
	- Version constraint ^0.8.20 is used by:
		-[^0.8.20](lib/openzeppelin-contracts/contracts/access/Ownable.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/token/ERC20/ERC20.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/Base64.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/Context.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/Panic.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/ShortStrings.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L5)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/cryptography/ECDSA.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/cryptography/Hashes.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/cryptography/MerkleProof.sol#L5)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/introspection/ERC165.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol#L5)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/math/SignedMath.sol#L4)
	- Version constraint >=0.6.2 is used by:
		-[>=0.6.2](lib/openzeppelin-contracts/contracts/interfaces/IERC1363.sol#L4)
		-[>=0.6.2](lib/openzeppelin-contracts/contracts/token/ERC20/extensions/IERC20Metadata.sol#L4)
		-[>=0.6.2](lib/openzeppelin-contracts/contracts/token/ERC721/IERC721.sol#L4)
		-[>=0.6.2](lib/openzeppelin-contracts/contracts/token/ERC721/extensions/IERC721Metadata.sol#L4)
	- Version constraint >=0.4.16 is used by:
		-[>=0.4.16](lib/openzeppelin-contracts/contracts/interfaces/IERC165.sol#L4)
		-[>=0.4.16](lib/openzeppelin-contracts/contracts/interfaces/IERC20.sol#L4)
		-[>=0.4.16](lib/openzeppelin-contracts/contracts/interfaces/IERC5267.sol#L4)
		-[>=0.4.16](lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol#L4)
		-[>=0.4.16](lib/openzeppelin-contracts/contracts/utils/introspection/IERC165.sol#L4)
	- Version constraint >=0.8.4 is used by:
		-[>=0.8.4](lib/openzeppelin-contracts/contracts/interfaces/draft-IERC6093.sol#L4)
	- Version constraint ^0.8.24 is used by:
		-[^0.8.24](lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol#L4)
		-[^0.8.24](lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L4)
		-[^0.8.24](lib/openzeppelin-contracts/contracts/utils/Strings.sol#L4)
		-[^0.8.24](lib/openzeppelin-contracts/contracts/utils/cryptography/EIP712.sol#L4)
		-[^0.8.24](lib/openzeppelin-contracts/contracts/utils/cryptography/MessageHashUtils.sol#L4)
		-[^0.8.24](src/Snow.sol#L2)
		-[^0.8.24](src/Snowman.sol#L2)
		-[^0.8.24](src/SnowmanAirdrop.sol#L2)
		-[^0.8.24](src/mock/MockWETH.sol#L2)
	- Version constraint >=0.5.0 is used by:
		-[>=0.5.0](lib/openzeppelin-contracts/contracts/token/ERC721/IERC721Receiver.sol#L4)

lib/openzeppelin-contracts/contracts/access/Ownable.sol#L4


## costly-loop
Impact: Informational
Confidence: Medium
 - [ ] ID-9
[Snowman.mintSnowman(address,uint256)](src/Snowman.sol#L43-L51) has costly operations inside a loop:
	- [s_TokenCounter ++](src/Snowman.sol#L49)

src/Snowman.sol#L43-L51


## low-level-calls
Impact: Informational
Confidence: High
 - [ ] ID-10
Low level call in [Snow.collectFee()](src/Snow.sol#L118-L124):
	- [(collected,None) = address(s_collector).call{value: address(this).balance}()](src/Snow.sol#L122)

src/Snow.sol#L118-L124


## naming-convention
Impact: Informational
Confidence: High
 - [ ] ID-11
Variable [Snow.s_buyFee](src/Snow.sol#L42) is not in mixedCase

src/Snow.sol#L42


 - [ ] ID-12
Parameter [Snow.changeCollector(address)._newCollector](src/Snow.sol#L126) is not in mixedCase

src/Snow.sol#L126


 - [ ] ID-13
Variable [Snowman.s_TokenCounter](src/Snowman.sol#L23) is not in mixedCase

src/Snowman.sol#L23


 - [ ] ID-14
Variable [Snow.i_weth](src/Snow.sol#L46) is not in mixedCase

src/Snow.sol#L46


 - [ ] ID-15
Variable [Snowman.s_SnowmanSvgUri](src/Snowman.sol#L24) is not in mixedCase

src/Snowman.sol#L24


## unindexed-event-address
Impact: Informational
Confidence: High
 - [ ] ID-16
Event [SnowmanAirdrop.SnowmanClaimedSuccessfully(address,uint256)](src/SnowmanAirdrop.sol#L54) has address parameters but no indexed parameters

src/SnowmanAirdrop.sol#L54


## unused-state
Impact: Informational
Confidence: High
 - [ ] ID-17
[SnowmanAirdrop.s_claimers](src/SnowmanAirdrop.sol#L42) is never used in [SnowmanAirdrop](src/SnowmanAirdrop.sol#L26-L151)

src/SnowmanAirdrop.sol#L42


## immutable-states
Impact: Optimization
Confidence: High
 - [ ] ID-18
[Snow.s_buyFee](src/Snow.sol#L42) should be immutable 

src/Snow.sol#L42


 - [ ] ID-19
[Snow.i_weth](src/Snow.sol#L46) should be immutable 

src/Snow.sol#L46


