

-- 保驾护航 活动展示小界面
acBjhhSD=newSmallDialog:new()

function acBjhhSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.closeBtnPic = "newUI_closeBtn3.png"

    G_ap("public/acBjhh/acBjhhEffImage")
    return nc
end

function acBjhhSD:dispose( ... )
    G_rj("public/acBjhh/acBjhh_bkg.png")
    G_rp("public/acBjhh/acBjhhEffImage")
end

function acBjhhSD:initOtherParams(params)
end

function acBjhhSD:initContent()

    self.bgLayer:setOpacity(0)
    self.bgLayer:setPositionY(G_VisibleSizeHeight/2+48)
    self.blackTouchCloseBg:setOpacity(0)
    self.closeBtnItem:setPosition(self.dialogWidth-50, 470)
    self.bgLayer:reorderChild(self.closeBtn, 10)

    local blackBg = G_addScale9Sp(self.dialogLayer, ccp(G_SW/2,G_SH/2), "BlackBg.png", CCRect(3, 3, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), childNum=0})
    blackBg:setOpacity(200)

    local bgSp = G_addSp_noPlist(self.bgLayer, "public/acBjhh/acBjhh_bkg.png", ccp(self.dialogWidth/2, self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=0})

    local timeWordLb = G_addLb(self.dialogLayer, ccp(G_SW/2-80, G_SH-110), getlocal("activity_timeLabel"), 20, {anchorCcp=ccp(1, 0.5), childNum=10, boldFlag=true, fColor=G_subTitleColor})
    local vo=acBjhhVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.dialogLayer,ccp(G_getPx(timeWordLb)+5,G_getPy(timeWordLb)),timeStr,20,{anchorCcp=ccp(0,0.5), childNum=10, boldFlag=true})

    local paramTb={}
    G_addInfoBtn(self.dialogLayer, self.layerNum, ccp(self.dialogWidth-50, G_getPy(timeWordLb)), 2, "acBjhh_info",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=10})

    local function gotoHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
        tradeWarVoApi:showMainDialog(3)
    end

    local gotoItem, gotoMenu, gotoLb = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2,30), getlocal("activity_heartOfIron_goto"), "newUI_btn22.png", "newUI_btn22.png", gotoHandler, {touchNum=6, childNum=10, anchorCcp=ccp(0.5,0.5)})
    gotoLb:setPositionY(G_getPy(gotoLb)+3)
    gotoLb:setColor(ccc3(55,41,17))

    G_addWrapLb(self.bgLayer,ccp(self.dialogWidth/2,60),getlocal("acBjhh_desc"),G_getLS(20,16),500,{anchorCcp=ccp(0.5,0), childNum=10, isBold=true,lbType="center",lbTypeV="bottom",fColor=ccc3(249,169,98)})

    -- 闪电动画
    G_addOneEff(self.dialogLayer, ccp(415, 1136-379), 10, "acBjhh_eff_light", {delay = 0.1, scale = 1, childNum=11, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})

    -- 钻石动画1
    local posTb1 = {ccp(495,300),ccp(505,290),ccp(495,300),}
    local gemSp1 = G_addSp(self.dialogLayer, ccp(posTb1[1].x, 1136-(posTb1[1].y)), "acBjhh_eff_gem1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
    if gemSp1 then
        local acMoveTo1 = CCMoveTo:create(1, ccp(posTb1[2].x, 1136-(posTb1[2].y)))
        local acMoveTo2 = CCMoveTo:create(1, ccp(posTb1[3].x, 1136-(posTb1[3].y)))
        local acSeq = G_getActionSequence({acMoveTo1, acMoveTo2})
        gemSp1:runAction(CCRepeatForever:create(acSeq))
    end

    -- 钻石动画2
    local posTb2 = {ccp(547,632),ccp(555,635),ccp(540,630),ccp(547,632),}
    local gemSp2 = G_addSp(self.dialogLayer, ccp(posTb2[1].x, 1136-(posTb2[1].y)), "acBjhh_eff_gem2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
    if gemSp2 then
        local acMoveTo1 = CCMoveTo:create(0.5, ccp(posTb2[2].x, 1136-(posTb2[2].y)))
        local acMoveTo2 = CCMoveTo:create(1, ccp(posTb2[3].x, 1136-(posTb2[3].y)))
        local acMoveTo3 = CCMoveTo:create(0.5, ccp(posTb2[4].x, 1136-(posTb2[4].y)))
        local acSeq = G_getActionSequence({acMoveTo1, acMoveTo2, acMoveTo3})
        gemSp2:runAction(CCRepeatForever:create(acSeq))
    end

    -- 钻石动画3
    local posTb3 = {ccp(200,350),ccp(215,360),ccp(200,350),}
    local gemSp3 = G_addSp(self.dialogLayer, ccp(posTb3[1].x, 1136-(posTb3[1].y)), "acBjhh_eff_gem3.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
    if gemSp3 then
        local acMoveTo1 = CCMoveTo:create(1, ccp(posTb3[2].x, 1136-(posTb3[2].y)))
        local acMoveTo2 = CCMoveTo:create(1, ccp(posTb3[3].x, 1136-(posTb3[3].y)))
        local acSeq = G_getActionSequence({acMoveTo1, acMoveTo2})
        gemSp3:runAction(CCRepeatForever:create(acSeq))
    end

    -- 钻石动画4
    local posTb4 = {ccp(290,390),ccp(295,395),ccp(285,385),ccp(290,390),}
    local gemSp4 = G_addSp(self.dialogLayer, ccp(posTb4[1].x, 1136-(posTb4[1].y)), "acBjhh_eff_gem4.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
    if gemSp4 then
        local acMoveTo1 = CCMoveTo:create(0.5, ccp(posTb4[2].x, 1136-(posTb4[2].y)))
        local acMoveTo2 = CCMoveTo:create(1, ccp(posTb4[3].x, 1136-(posTb4[3].y)))
        local acMoveTo3 = CCMoveTo:create(0.5, ccp(posTb4[4].x, 1136-(posTb4[4].y)))
        local acSeq = G_getActionSequence({acMoveTo1, acMoveTo2, acMoveTo3})
        gemSp4:runAction(CCRepeatForever:create(acSeq))
    end
end