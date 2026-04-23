extends Node
class_name BlockchainService

# Polygon / Web3 预留接口层

func mint_gem(type: int, amount: int) -> void:
    var msg = "[区块链预留] MINT: 尝试在 Polygon 上铸造 %d x 宝石类型(ID:%d) ..." % [amount, type]
    print(msg)
    # TODO: 在此调用 JavaScriptBridge 从而唤起浏览器的 MetaMask 等
    # 例如：JavaScriptBridge.eval("window.ethereum.request(...)")

func sync_assets() -> void:
    print("[区块链预留] SYNC: 从 Polygon 同步该地址的 ERC-1155 资产余额...")
