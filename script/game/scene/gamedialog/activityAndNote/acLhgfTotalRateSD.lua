-- 礼花工坊 大工坊速率详情弹板
acLhgfTotalRateSD=newSmallDialog:new()

function acLhgfTotalRateSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    
	return nc
end


function acLhgfTotalRateSD:disposeOther()

end

function acLhgfTotalRateSD:initOtherParams(params)

end

function acLhgfTotalRateSD:sortReward()


end

function acLhgfTotalRateSD:initContent()

    local mainLvCfg = acLhgfVoApi:getAcCfg("headquarter")
    self.mainLvCfg = mainLvCfg
    self.curMainLv = acLhgfVoApi:getMainLv() -- 当前总工坊等级
    self.vipFlag = acLhgfVoApi:getMaxUnlockPri() -- 特权解锁状态

    self:addSubFacInfo()

    -- 小工坊额外产出
    local curAddNum = 0
    if self.curMainLv > 0 then
        local curMainCfg = self.mainLvCfg[self.curMainLv]
        curAddNum = curMainCfg.up*60
    end
    G_addWrapLb(self.bgLayer,ccp(self.dialogWidth/2, 55), getlocal("ac_lhgf_lbAddExtra", {curAddNum}), G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center", childNum=1, fColor=ccc3(244, 135, 57)})
end

function acLhgfTotalRateSD:addSubFacInfo()
    local nodeW, nodeH = self.dialogWidth, self.dialogHeight
    self.botNode = CCNode:create()
    self.botNode:setAnchorPoint(ccp(0.5, 0.5))
    self.botNode:setPosition(ccp(self.dialogWidth/2, self.dialogHeight/2))
    self.botNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.bgLayer:addChild(self.botNode, 2)


    local cellH = 103
    local cellBeginY = nodeH - 50
    local iconX = 72

    self.subFacInfo = {
        f1={showIcon="ac_lhgf_material1.png", numColor=ccc3(255, 247, 207)},
        f2={showIcon="ac_lhgf_material2.png", numColor=ccc3(212, 229, 255)},
        f3={showIcon="ac_lhgf_material3.png", numColor=ccc3(255, 255, 255)},
        f4={showIcon="ac_lhgf_material4.png", numColor=ccc3(255, 247, 207)},
        f5={showIcon="ac_lhgf_material5.png", numColor=ccc3(223, 211, 254)},
    }

    local subFacCfg = acLhgfVoApi:getAcCfg("branch")
    local subFacNum = #subFacCfg

    local tatalRate, subRateTb, vipUp, mainUp = acLhgfVoApi:getTotalRate()

    local canUpGrade = true
    for i = 1, subFacNum, 1 do
        local showCfg = self.subFacInfo["f"..i]
        -- 背景
        local cellBg = G_addSp(self.botNode, ccp(nodeW/2, cellBeginY - (i-1)*cellH), "ac_lhgf_bg1.png", {anchorCcp=ccp(0.5, 1), childNum=1, scale=1})
        -- 图标
        local showSp = G_addSp(cellBg, ccp(iconX, G_getH(cellBg)/2), showCfg.showIcon, {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})

        local pIcon = G_addSp(cellBg, ccp(183, G_getH(cellBg)/2), acLhgfVoApi:getCoinPic(), {anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.5})
        -- 当前指标
        local baseValue = (acLhgfVoApi:getSubFacBaseRate(i) or 0) + mainUp
        local vipAdd = baseValue*vipUp

        -- local totalNum = baseValue + vipAdd
        -- 总值
        local lb_total = G_addLb(cellBg,ccp(210, G_getH(cellBg)/2), getlocal("ac_lhgf_lbRate", {baseValue*60}),20,{anchorCcp=ccp(0, 0.5), childNum=2, fColor=showCfg.numColor})
        -- vip加成值
        local lb_vipAdd = G_addLb(cellBg,ccp(325, G_getH(cellBg)/2), getlocal("ac_lhgf_lbAddVip", {vipAdd*60}),20,{anchorCcp=ccp(0, 0.5), childNum=2, fColor=G_ColorGreenNew})
    end

end