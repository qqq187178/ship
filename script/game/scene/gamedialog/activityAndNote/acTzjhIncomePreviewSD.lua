-- 每日活跃对应收益
acTzjhIncomePreviewSD=newSmallDialog:new()

function acTzjhIncomePreviewSD:new(pIdx, gIdx)
	local nc = {
    }
    setmetatable(nc, self)

    nc.pIdx = pIdx
    nc.gIdx = gIdx

	self.__index=self
	return nc
end

function acTzjhIncomePreviewSD:initContent()
    local cfg = acTzjhVoApi:getAcCfg()
    local vo=acTzjhVoApi:getAcVo()

    local topBg = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-48), "ac_tzjh_topBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    local lb_day = G_addWrapLb(topBg, ccp(65, G_getH(topBg)/2), getlocal("ac_tzjh_day"), G_getLS(20,18), 126, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})
    G_addLb(topBg, ccp(325, 63), getlocal("ac_tzjh_target"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})

    self.cellW = G_getW(topBg)
    local xTb = {191, 325, 457}
    local y1 = 20
    for i = 1, #xTb, 1 do
        G_addLb(topBg, ccp(xTb[i], y1), cfg.taskTarget[i], G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    end

    local gCfg = cfg.giftList[self.pIdx][self.gIdx]
    local incomeCfg = gCfg.n
    local beginY = self.dialogHeight-140
    local daInfo = vo.da or {}
    for i = 1, #incomeCfg, 1 do
        local bg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, beginY-(i-1)*65), "ac_tzjh_listBg.png", CCRect(126,30,1,1), CCSizeMake(self.cellW, 60), {anchorCcp=ccp(0.5, 1)})
        G_addLb(bg, ccp(65, G_getH(bg)/2), getlocal("activity_sevendays_dayCount", {i}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})

        -- 奖励、数量
        local pInfo = FormatItem(gCfg.p)[1]
        for ii = 1, #incomeCfg[i], 1 do
            local daValue = daInfo[i] or 0
            G_addItem(bg, self.layerNum, ccp(xTb[ii]-30, G_getH(bg)/2), 50, pInfo, {anchorCcp=ccp(0.5,0.5),childNum=2,touchNum=3,isNoBg=true})
            local lb_num = G_addLb(bg, ccp(xTb[ii], G_getH(bg)/2), "x"..incomeCfg[i][ii], G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
            lb_num:setColor(daValue >= cfg.taskTarget[ii] and ccc3(255, 227, 122) or ccc3(113, 120, 130))
        end
    end

    -- 前往 
    local lb_go = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-497), getlocal("ac_tzjh_goto"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(75, 226, 125)})
    G_labelAddUnderLine(lb_go, kCCTextAlignmentCenter, ccc3(75, 226, 125))
    local function goFunc()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        local layerNum = self.layerNum + 1
        self:close()
        G_goToDialog("da", layerNum, true)
    end
    G_addScale9Sp(lb_go, getCenterPoint(lb_go), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(lb_go), math.max(G_getH(lb_go), 40)), {anchorCcp=ccp(0.5, 0.5), touchNum=3, layerNum=self.layerNum, callFun=goFunc, opacity=0})
    -- 描述
    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, G_getLS(40, 20)), getlocal("ac_tzjh_desc2"), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0), lbType="center", lbTypeV="bottom", childNum=1, fColor=ccc3(249, 169, 98)})
end

function acTzjhIncomePreviewSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
end
