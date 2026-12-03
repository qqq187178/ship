-- 佣兵挑战 帮助奖励预览
ybtzHelpRewardSD=newSmallDialog:new()

function ybtzHelpRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function ybtzHelpRewardSD:disposeOther()
    G_rj("public/ybtz/ybtz_helpBg.png")
end

function ybtzHelpRewardSD:initContent()
	-- banner、描述
	local bannerSp = G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_helpBg.png", ccp(self.dialogWidth*0.5, self.dialogHeight-50), {anchorCcp=ccp(0.5, 1), childNum=0})
	local lbX = 30
	local descLb = G_addWrapLb(bannerSp, ccp(lbX, G_getH(bannerSp)-40), getlocal("ybtz_lb_helpDesc"), G_getLS(20,16), G_getW(bannerSp)-lbX*2, {anchorCcp=ccp(0, 1), lbType="left"})

	local beginY = bannerSp:getPositionY()-G_getH(bannerSp)-7
	for i = 1, 2, 1 do
		local rBg = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, beginY), "ybtz_helpRBg"..i..".png", {anchorCcp=ccp(0.5,1), childNum=0})
		local rTitle = G_addWrapLb(rBg, ccp(10, G_getH(rBg)-17), getlocal("ybtz_lb_helpRTitle"..i), G_getLS(20,16), 260, {anchorCcp=ccp(0, 0.5), lbType="left"})

		-- 奖励
		local rCfg = ybtzVoApi:getCfg(i == 1 and "eitem" or "aitem")
		local rTb = FormatItem(rCfg, nil, true)
		local iconSpaceX = 10
		local iconW = 80
		local iconBeginX = 20 + iconW/2

		for k, v in pairs(rTb) do
			local iconX = iconBeginX + (k-1)*(iconSpaceX+iconW)
			G_addItem(rBg, self.layerNum, ccp(iconX, 10+iconW/2), iconW, v, {anchorCcp = ccp(0.5,0.5),isShowNum=true,touchNum=3,showFdj=true,layerNum=self.layerNum})
		end

		-- 获得奖励次数
		local rTime = ybtzVoApi:getHelpRewardTime()
		local rLimit = ybtzVoApi:getCfg(i == 1 and "erew" or "arew")
		if i == 2 then
			rTime = ybtzVoApi:getGatherRewardTime()
		end
		G_addWrapLb(rBg, ccp(G_getW(rBg) - 5, rTitle:getPositionY()), getlocal("ybtz_lb_rewardDaily", {rTime, rLimit}), G_getLS(20,16), 240, {anchorCcp=ccp(1, 0.5), lbType="right"})

		beginY = beginY - G_getH(rBg) - 3
	end

end