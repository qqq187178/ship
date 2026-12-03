--[[
	排行榜奖励预览
]]

local crazytankTowerPreviewDialog = class("crazytankTowerPreviewDialog", smallDialog:new())

function crazytankTowerPreviewDialog:dispose()
    eventDispatcher:removeEventListener("crazytank.tower.preview.close", self.closeListener)
    self.closeListener = nil

    crazytankVoApi:removeShowedDialog(self)
	self = nil
end

function crazytankTowerPreviewDialog:ctor(layerNum)
	self.layerNum = layerNum
    crazytankVoApi:addShowedDialog(self)

    local sd_w, sd_h = 485, 640

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)
    local titleCfg = {getlocal("super_weapon_challenge_reward_preview") }
    self.bgLayer =  G_CreateCrazytank_SmallDialog3(CCSizeMake(sd_w, sd_h), titleCfg, handler(self, self.close), self.layerNum,{addBlackBg = true} )

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

	G_addWrapLb2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 65), getlocal("crazytank_tower_reward"), G_getLS(21, 18), G_getW(self.bgLayer), 
						{ fColor = G_ColorYellowPro,  bold = true, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})


    local tvbg = G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, sd_h - 100 ), "crazytank_newUIBg5.png", CCRect(40, 40, 2, 2),
                         CCSizeMake(sd_w - 10, sd_h - 120), {anchorCcp = ccp(0.5, 1)})
    local rankTitleLb = G_addWrapLb2(tvbg, ccp(70, G_getH(tvbg) - 25 ) , getlocal("rank"), G_getLS(22, 18), 70, { fColor = ccc3(139,139,139), anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    local rewardTitleLb = G_addWrapLb2(tvbg, ccp(320, G_getH(tvbg) - 25 ), getlocal("award"), G_getLS(22, 18), 450, {fColor = ccc3(139,139,139), anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    local rankRewardCfg = crazytankVoApi:getTowerCfg().towersp
    local cellNum = #rankRewardCfg

    local tvWidth, tvHeight, cellHeight = 550, 464, 81

    self.rewardListTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), cellNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local rcfg = rankRewardCfg[idx + 1]

        local itemBg = G_addSp3(cell, ccp(tvWidth * 0.5, cellHeight), "crazytank_newrankrcellbg.png", {anchorCcp = Anchor.UpperCenter})
        local numBg = G_addSp3(itemBg, ccp(60, G_getH(itemBg) * 0.5 ), "crazytank_newranknumbg.png", {anchorCcp = ccp(0.5, 0.5)})

        local rangestr, fontSize = "", G_getLS(24, 24)
        if not rcfg.rank[2] then
            rangestr = rcfg.rank[1]
        else
            rangestr = string.format("%d-%d", rcfg.rank[1], rcfg.rank[2])
            fontSize = G_getLS(18, 18)
        end
        local rankRangeLb = G_addLb(numBg, getCenterPoint(numBg), rangestr, fontSize, {anchorCcp = Anchor.MiddleCenter})

        local rewardList = crazytankVoApi:FormatItem(rcfg.re, nil, true)
        local sx = G_getCenterSx(466, 65, #rewardList, 10)

        for k, v in pairs(rewardList) do
            local icon = G_getItemIcon2(v, 65, true, self.layerNum + 1, nil, {priority = -(self.layerNum - 1) * 20 - 2})
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(ccp(82 + sx + (k - 1) * 75, G_getH(itemBg) * 0.5))
            itemBg:addChild(icon)
        end

    end)
    self.rewardListTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.rewardListTv:setPosition(ccp((sd_w - tvWidth) * 0.5, 30))
    self.rewardListTv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.rewardListTv, 2)

    sceneGame:addChild(self.dialogLayer, self.layerNum)


    self.closeListener = function (event, data)
        self:close()
    end
    eventDispatcher:addEventListener("crazytank.tower.preview.close", self.closeListener)     
end

return crazytankTowerPreviewDialog