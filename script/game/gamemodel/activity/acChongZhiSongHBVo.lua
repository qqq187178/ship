acChongZhiSongHBVo=activityVo:new()

function acChongZhiSongHBVo:updateSpecialData(data)
	if data.reward then
		self.reward = data.reward
	end

    if data.f then
        self.f = data.f
    end
    if data.v then
        self.gems = data.v
    end
    if data.rs then
        self.rs = data.rs
    end
end