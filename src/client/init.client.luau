--!strict

const CameraController = require(script.CameraController)
const CommandController = require(script.CommandController)
const GiftController = require(script.GiftController)
const GiftEffectsController = require(script.GiftEffectsController)
const GiftSoundController = require(script.GiftSoundController)
const OpeningController = require(script.OpeningController)
const PreloadController = require(script.PreloadController)
const PromptController = require(script.PromptController)
const RewardController = require(script.RewardController)
const SyncController = require(script.SyncController)
const TimerController = require(script.TimerController)

-- First, because loading takes a while
PreloadController.start()
CameraController.start()
GiftController.start()
GiftEffectsController.start()
GiftSoundController.start()
OpeningController.start()
PromptController.start()
RewardController.start()
SyncController.start()
TimerController.start()
-- Last, because it waits for the server
CommandController.start()
