zjdmxSoundMag = {
	playIdTb={}
}

-- 1舰炮
-- 2激光炮
-- 3反舰导弹命中后爆炸播放、水雷爆炸播放
-- 4环绕技能
function zjdmxSoundMag:playSound(soundType, isloop)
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

	local audioUrl="audio/zjdmx/zjdmx_sound"..soundType..".mp3"
	local playID = SimpleAudioEngine:sharedEngine():playEffect(audioUrl, isloop)
	table.insert(self.playIdTb, playID)
	return playID
end

function zjdmxSoundMag:stopSound(soundId)
	SimpleAudioEngine:sharedEngine():stopEffect(soundId)
end

function zjdmxSoundMag:stopAllSound()
	for k,v in pairs(self.playIdTb) do
		if v then
			SimpleAudioEngine:sharedEngine():stopEffect(v)
		end
	end
end

function zjdmxSoundMag:hasSound(soundId)
	for k,v in pairs(self.playIdTb) do
		if v==soundId then
			return true
		end
	end
	return false
end
