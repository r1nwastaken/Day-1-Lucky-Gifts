--!strict

const GiftController = require(script.GiftController)
const GiftEffectsController = require(script.GiftEffectsController)
const GiftSoundController = require(script.GiftSoundController)
const PromptController = require(script.PromptController)
const RewardController = require(script.RewardController)

GiftController.start()
GiftEffectsController.start()
GiftSoundController.start()
PromptController.start()
RewardController.start()
