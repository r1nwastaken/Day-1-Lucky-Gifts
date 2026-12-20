--!strict

const CommandController = require(script.CommandController)
const GiftController = require(script.GiftController)
const GiftEffectsController = require(script.GiftEffectsController)
const GiftSoundController = require(script.GiftSoundController)
const PromptController = require(script.PromptController)
const RewardController = require(script.RewardController)
const SyncController = require(script.SyncController)
const TimerController = require(script.TimerController)

GiftController.start()
GiftEffectsController.start()
GiftSoundController.start()
PromptController.start()
RewardController.start()
SyncController.start()
TimerController.start()
-- Last, because it waits for the server
CommandController.start()
