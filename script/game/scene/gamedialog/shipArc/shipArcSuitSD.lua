-- 套装效果
shipArcSuitSD=newSmallDialog:new()

function shipArcSuitSD:new(suitNum)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.suitNum = suitNum
	return nc
end

function shipArcSuitSD:disposeOther()
end

function shipArcSuitSD:initContent()
    local curActiveIdx, nextIdx = shipArcVoApi:getActiveSuitIdx(self.suitNum)
    local beginY = self.dialogHeight - 52
    local descLbX = 30
    local attLbX = 375

    if curActiveIdx then -- 当前激活的套装属性
        local curTitleBg = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, beginY), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5, 1)})
        G_addLb(curTitleBg, getCenterPoint(curTitleBg), getlocal("ac_wcguess_lb6"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
        
        local suitCfg = shipArcVoApi:getSuitCfg(curActiveIdx)
        local needNum = suitCfg.num
        local needQuality = suitCfg.id
        local needStar = suitCfg.star

        -- 品质
        local descLb = G_addWrapLb(self.bgLayer, ccp(descLbX, curTitleBg:getPositionY()-75), getlocal("shipArc_lb_suitDesc", {needNum, getlocal("plane2_color_"..(needQuality)), needStar}), G_getLS(18,16), 280, {anchorCcp=ccp(0, 1), childNum=2,lbType="left"})
        -- 品质点
        local reachNum = shipArcVoApi:getArcNumByQuality(needQuality, needStar)
        local dotY = descLb:getPositionY()-G_getH(descLb)-26
        for i = 1, math.min(reachNum, needNum), 1 do
            local dotSp = G_addSp(self.bgLayer, ccp(35+(i-1)*35, dotY), "shipArc_dot"..needQuality..".png", {anchorCcp=ccp(0, 0.5)})
        end
        -- 属性
        local attTb = shipArcVoApi:getSuitAtt(curActiveIdx, self.suitNum)
        local attFormat = armyUniformTechVoApi:formatCurAtt(attTb)
        for i = 1, #attFormat, 1 do
            local nLb = G_addLb(self.bgLayer, ccp(attLbX, descLb:getPositionY() - 10 - (i-1)*35), attFormat[i].nStr, 18, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=ccc3(211, 211, 211)})
            local vLb = G_addLb(self.bgLayer, ccp(attLbX+G_getW(nLb)+5, nLb:getPositionY()), attFormat[i].vStr, 18, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorGreenNew})
        end
        local attBg = G_addScale9Sp(curTitleBg, ccp(G_getW(curTitleBg)/2, G_getH(curTitleBg)), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-15, #attFormat*35 + 110), {anchorCcp=ccp(0.5, 1), childNum=-1})
        beginY = beginY - G_getH(attBg) - 3
    end

    if nextIdx then -- 下一级属性信息
        local nextTitleBg = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, beginY), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5, 1)})
        G_addLb(nextTitleBg, getCenterPoint(nextTitleBg), getlocal("heroMiniSter_lb1"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
        
        local suitCfg = shipArcVoApi:getSuitCfg(nextIdx)
        local needNum = suitCfg.num
        local needQuality = suitCfg.id
        local needStar = suitCfg.star

        -- 品质
        local descLb = G_addWrapLb(self.bgLayer, ccp(descLbX, nextTitleBg:getPositionY()-75), getlocal("shipArc_lb_suitDesc", {needNum, getlocal("plane2_color_"..(needQuality)), needStar}), G_getLS(18,16), 280, {anchorCcp=ccp(0, 1), childNum=2,lbType="left"})
        -- 品质点
        local reachNum = shipArcVoApi:getArcNumByQuality(needQuality, needStar)
        local dotY = descLb:getPositionY()-G_getH(descLb)-26
        for i = 1, math.min(reachNum, needNum), 1 do
            local dotSp = G_addSp(self.bgLayer, ccp(35+(i-1)*35, dotY), "shipArc_dot"..needQuality..".png", {anchorCcp=ccp(0, 0.5)})
        end
        -- 属性
        local attTb = shipArcVoApi:getSuitAtt(nextIdx, self.suitNum)
        local attFormat = armyUniformTechVoApi:formatCurAtt(attTb)
        for i = 1, #attFormat, 1 do
            local nLb = G_addLb(self.bgLayer, ccp(attLbX, descLb:getPositionY() - 10 - (i-1)*35), attFormat[i].nStr, 18, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=ccc3(211, 211, 211)})
            local vLb = G_addLb(self.bgLayer, ccp(attLbX+G_getW(nLb)+5, nLb:getPositionY()), attFormat[i].vStr, 18, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorGreenNew})
        end
        local attBg = G_addScale9Sp(nextTitleBg, ccp(G_getW(nextTitleBg)/2, G_getH(nextTitleBg)), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-15, #attFormat*35 + 110), {anchorCcp=ccp(0.5, 1), childNum=-1})

    end
end