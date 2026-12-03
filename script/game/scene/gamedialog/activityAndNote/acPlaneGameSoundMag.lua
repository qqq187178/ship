acPlaneGameSoundMag = {
	playIdTb={}
}

-- 1-准备音乐.mp3
-- 2-子弹发射.m4a
-- 3-受击音效.m4a
-- 4-1-爆炸音效.mp3
-- 5-2-BOSS爆炸并行.mp3
-- 6-1-获得道具.mp3
-- 7-2-金币音效.mp3
-- 8-BOSS来袭.mp3
-- 9-1-战斗关卡.mp3
-- 10-2-战斗关卡.mp3
function acPlaneGameSoundMag:playSound(soundType, isloop)
	local effectSetting=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_effectSetting")
    if effectSetting==2 or effectSetting > 100 then
        local volumeValue = 100
        if effectSetting >= 100 then
            volumeValue = effectSetting - 100
        end
        volumeValue = volumeValue/100
        if SimpleAudioEngine:sharedEngine():getEffectsVolume() ~= volumeValue then
            SimpleAudioEngine:sharedEngine():setEffectsVolume(volumeValue)
        end
    end

	local audioUrl="audio/planeGameSound/sound"..soundType..".mp3"
	local playID = SimpleAudioEngine:sharedEngine():playEffect(audioUrl, isloop)
	table.insert(self.playIdTb, {playID})
	return playID
end

function acPlaneGameSoundMag:stopSound(soundId)
	SimpleAudioEngine:sharedEngine():stopEffect(soundId)
end

function acPlaneGameSoundMag:stopAllSound()
	-- SimpleAudioEngine:sharedEngine():stopAllEffects()
	for k,v in pairs(self.playIdTb) do
		if v and v[1] then
			SimpleAudioEngine:sharedEngine():stopEffect(v[1])
		end
	end
end

function acPlaneGameSoundMag:hasSound(soundId)
	for k,v in pairs(self.playIdTb) do
		if v==soundId then
			return true
		end
	end
	return false
end
