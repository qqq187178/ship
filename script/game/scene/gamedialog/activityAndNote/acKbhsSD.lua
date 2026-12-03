

-- -- 狂暴海兽活动展示小界面
acKbhsSD=newSmallDialog:new()

function acKbhsSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.effSpTb = {}

    G_ap("public/alienMonster/alienMonsterEffImage1")
    return nc
end

function acKbhsSD:dispose( ... )
    G_rj("public/acKbhs/acKbhs_bkg1.png")
    G_rj("public/acKbhs/acKbhs_bkg2.png")
    G_rj("public/alienMonster/alienMonster_blueBg1.jpg")

    G_rp("public/alienMonster/alienMonsterEffImage1")
end

function acKbhsSD:initOtherParams(params)
end

function acKbhsSD:initContent()

    G_addSp_noPlist(self.bgLayer, "public/acKbhs/acKbhs_bkg1.png", ccp(self.dialogWidth/2, self.dialogHeight-55), {anchorCcp=ccp(0.5, 1), childNum=1})
    local descBgSp = G_addSp_noPlist(self.bgLayer, "public/acKbhs/acKbhs_bkg2.png", ccp(self.dialogWidth, self.dialogHeight-125), {anchorCcp=ccp(1, 1), childNum=2})
    G_addWrapLb(descBgSp, ccp(G_getW(descBgSp)/2, G_getH(descBgSp)/2), getlocal("acKbhs_desc"), G_getLS(20,16), G_getW(descBgSp) - 60, {anchorCcp=ccp(0.5, 0.5), lbType="left", lbTypeV="center"})

    G_addLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-80), getlocal("activity_timeLabel"), 20, {anchorCcp=ccp(0.5, 0.5)})
    local vo=acKbhsVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-100),timeStr,20,{anchorCcp=ccp(0.5,0.5)})

    local paramTb={}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-40, self.dialogHeight-90), 3, "acKbhs_info",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})

    self.mapBgSp = G_addSp_noPlist(self.bgLayer, "public/alienMonster/alienMonster_blueBg1.jpg", ccp(self.dialogWidth/2, G_getPy(descBgSp)-G_getH(descBgSp)), {anchorCcp=ccp(0.5, 1), childNum=3})

    G_addWrapLb(self.mapBgSp, ccp(G_getW(self.mapBgSp)/2, 30), getlocal("acKbhs_mapDesc"), 22, G_getW(self.mapBgSp) - 40, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center", isBold=true, fColor=G_newYellowColor, childNum=11})

    local function gotoHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
        G_closeAllCommonDialog()
        if mainUI then
            mainUI:changeToWorld()
        end
        nearSearchVoApi:openDialog(sceneGame, 3, 3)
    end

    local gotoItem = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2,50), getlocal("acKbhs_gotoFight"), "newUI_btn4.png", "newUI_btn4.png", gotoHandler, {touchNum=6, childNum=3, anchorCcp=ccp(0.5,0.5)})
    
    for i = 1, 6, 1 do
        self:showMapAction(i, (i-1)*0.5)
    end
end

function acKbhsSD:showMapAction(idx, delay1)

    if self:checkLayerValid() == false then
        do return end
    end

    local effSp = self.effSpTb[idx]

    if G_isNull(effSp) == true then
        effSp = G_addSp(self.mapBgSp, ccp(9999,9999), "alienMonster_eff_1_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10, opacity=0})
        G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
        self.effSpTb[idx] = effSp
    end

    local acDelay = CCDelayTime:create(1.5 + (delay1 or 0))

    local fadeIn = CCFadeIn:create(0.01)

    local mapW, mapH = G_getW(self.mapBgSp), G_getH(self.mapBgSp)
    local minX, maxX = 60, mapW-60
    local minY, maxY = 60, mapH-60
    local x = math.random(minX, maxX)
    local y = math.random(minY, maxY)
    effSp:setPosition(x, y)
    local action = G_getImageSequenceAnimate("alienMonster_eff_1_",1,10,0.1,false)

    local fadeOut = CCFadeOut:create(0.01)

    local function endHandler()
        self:showMapAction(idx, delay1)
    end
    local endFunc = CCCallFunc:create(endHandler)

    effSp:runAction(G_getActionSequence({acDelay, fadeIn, action, fadeOut, endFunc}))
end