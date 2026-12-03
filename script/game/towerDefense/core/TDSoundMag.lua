TDSoundMag = {
	playIdTb={}
}

-- 1报警音.mp3
-- 2发射音效-导弹塔的副本.mp3
-- 3发射音效-火焰喷射塔.mp3
-- 4发射音效-机枪塔.mp3
-- 5防御塔建造.mp3
-- 6防御塔升级.mp3
-- 7受击音效-导弹塔.mp3
-- 8受击音效-电磁塔.mp3
function TDSoundMag:playSound(soundType, isloop, tower)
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

	local audioUrl="audio/tdSound/sound"..soundType..".mp3"
	local playID = SimpleAudioEngine:sharedEngine():playEffect(audioUrl, isloop)
	table.insert(self.playIdTb, {playID, tower})
	return playID
end

function TDSoundMag:stopSound(soundId)
	SimpleAudioEngine:sharedEngine():stopEffect(soundId)
end

function TDSoundMag:stopAllSound()
	-- SimpleAudioEngine:sharedEngine():stopAllEffects()
	for k,v in pairs(self.playIdTb) do
		if v and v[1] then
			SimpleAudioEngine:sharedEngine():stopEffect(v[1])
			if v[2] then
				v[2].attSoundId=-1
			end
		end
	end
end

function TDSoundMag:hasSound(soundId)
	for k,v in pairs(self.playIdTb) do
		if v==soundId then
			return true
		end
	end
	return false
end
