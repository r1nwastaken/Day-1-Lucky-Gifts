--!strict

const CoinService = require(script.CoinService)
const GiftService = require(script.GiftService)
const SyncService = require(script.SyncService)

SyncService.start()
CoinService.start()
GiftService.start()
