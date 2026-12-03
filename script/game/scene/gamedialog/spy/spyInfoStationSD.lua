
-- 间谍系统 间谍or情报点小界面（卫星情报战用）
spyInfoStationSD=newSmallDialog:new()

function spyInfoStationSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.showType = nil   -- 1=间谍 2=情报

    return nc
end

function spyInfoStationSD:disposeOther()
    if self.showType == 1 then
        G_rp("public/spy/spyRoleImage")
    end
end

function spyInfoStationSD:initOtherParams(params)
    if params.spyIdx then
        self.spyIdx = params.spyIdx
        self.showType = 1
    end

    if params.infoIdx then
        self.showType = 2
        self.infoIdx = params.infoIdx
    end
end

function spyInfoStationSD:initContent()
    if self.showType == 1 then
        G_ap("public/spy/spyRoleImage")
        self:initSpy()
    elseif self.showType == 2 then
        self:initInformation()
    end
end

function spyInfoStationSD:initSpy()

    self.pauseTick = true

    if G_isNull(self.spyLayer) == false then
        self.spyLayer:removeFromParentAndCleanup(true)
        self.spyLayer = nil
    end
    
    self.spyLayer = CCLayer:create()
    self.spyLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.spyLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.spyLayer, 1)

    local arrestStatus, arrestLeftTime = spyVoApi:getCurSpyArrestStatus(self.spyIdx)
    local spyCfg = spyVoApi:getSpyCfg(self.spyIdx)

    local qualitySp = G_addSp(self.spyLayer, ccp(0,self.dialogHeight-5), "spy_quality"..spyCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.3,0.5), childNum=1, scale=0.6})

    local bgSp = G_addSp(self.spyLayer, ccp(90,self.dialogHeight+12), "spy_arrestPicBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

    G_addSp(bgSp, ccp(G_getW(bgSp)/2,G_getH(bgSp)/2), "spy_main_role"..self.spyIdx..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.65})

    local lineSp = G_addSp(self.spyLayer, ccp(G_getW(self.spyLayer)/2,self.dialogHeight-190), "newUI_line8.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local lb1 = G_addLb(self.spyLayer, ccp(195, self.dialogHeight-80), getlocal("spy_nameWord"), G_getLS(20,16), {anchorCcp=ccp(0,1), childNum=3})

    G_addLb(self.spyLayer, ccp(G_getPx(lb1)+G_getW(lb1), G_getPy(lb1)-G_getH(lb1)/2), spyVoApi:getSpyNameStr(self.spyIdx), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3, fColor=G_AccessoryColorTb[spyCfg.quality]})

    local lb2 = G_addLb(self.spyLayer, ccp(G_getPx(lb1), G_getPy(lb1)-G_getH(lb1)-30), getlocal("spy_needTime"), G_getLS(20,16), {anchorCcp=ccp(0,1), childNum=3})

    G_addLb(self.spyLayer, ccp(G_getPx(lb2)+G_getW(lb2), G_getPy(lb2)-G_getH(lb2)/2), GetTimeStrForFleetSlot(spyCfg.time), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3})

    if arrestStatus == 0 or arrestStatus == 2 then
        local function clickHandler(tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function rCallBack()
                if arrestStatus == 0 then
                    self:initSpy()
                else
                    local spyIdx = self.spyIdx
                    spyVoApi:showSXDialog(3, spyIdx)
                    if self.parent and self.parent.close then
                        self.parent:close()
                    end
                    self:close()
                end
            end
            if arrestStatus == 0 then
                if arrestStatus == 0 and spyCfg.needspy and spyCfg.needlv and spyVoApi:getSpyLv(spyCfg.needspy) < spyCfg.needlv then
                    G_showTipsDialog(getlocal("spy_needPrePrompt",{spyVoApi:getSpyNameStr(spyCfg.needspy),spyCfg.needlv}))
                    do return end
                end
                spyVoApi:requestArrestStart(rCallBack,self.spyIdx)
            else
                spyVoApi:requestArrestOk(rCallBack,self.spyIdx)
            end
        end
        local btnPic, btnName = "newUI_btn5.png", getlocal("spy_main_catch1")
        if arrestStatus == 2 then
            btnPic, btnName = "newUI_btn6.png", getlocal("spy_main_catch")
        end
        local btnItem, btnMenu = G_addBtn(self.spyLayer, self.layerNum, ccp(0, 0), btnName, btnPic,btnPic, clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=5})
        btnItem:setPosition(G_getW(self.spyLayer)/2,40)

        if arrestStatus == 0 and spyCfg.needspy and spyCfg.needlv and spyVoApi:getSpyLv(spyCfg.needspy) < spyCfg.needlv then
            G_addWrapLb(self.spyLayer, ccp(G_getPx(btnItem), G_getPy(btnItem)+G_getH(btnItem)/2+5), getlocal("spy_needPrePrompt",{spyVoApi:getSpyNameStr(spyCfg.needspy),spyCfg.needlv}), G_getLS(20,16), G_getW(self.spyLayer)-50,{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom",childNum=1, fColor=G_weakWarningColor})
        end
    else
        AddProgramTimer(self.spyLayer,ccp(G_getW(self.spyLayer)/2,40),211,222,GetTimeStrForFleetSlot(arrestLeftTime),"newUI_proBkg.png","newUI_pro.png",233)
        self.barSp = tolua.cast(self.spyLayer:getChildByTag(211),"CCProgressTimer")
        self.barSp:setPercentage((spyCfg.time-arrestLeftTime)/spyCfg.time*100)
    end

    self.curStatus = arrestStatus

    self.pauseTick = nil
end

function spyInfoStationSD:initInformation()

    self.pauseTick = true

    if G_isNull(self.infoLayer) == false then
        self.infoLayer:removeFromParentAndCleanup(true)
        self.infoLayer = nil
    end
    
    self.infoLayer = CCLayer:create()
    self.infoLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.infoLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.infoLayer, 1)

    local infoData = spyVoApi:getBoxInfoData(self.infoIdx)
    local infoId = infoData[1]
    local infoCfg = spyVoApi:getCfg("box")[infoId]

    local picSp = G_addSp(self.infoLayer, ccp(85,self.dialogHeight-60), "spy_taskLogo.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local lb1 = G_addLb(self.infoLayer, ccp(190, self.dialogHeight-65), getlocal("spy_main_infoName"), G_getLS(20,16), {anchorCcp=ccp(0,1), childNum=3, fColor=G_AccessoryColorTb[infoCfg.boxcolor]})

    local lb2 = G_addLb(self.infoLayer, ccp(G_getPx(lb1), G_getPy(lb1)-G_getH(lb1)-30), getlocal("spy_needTime"), G_getLS(20,16), {anchorCcp=ccp(0,1), childNum=3})

    G_addLb(self.infoLayer, ccp(G_getPx(lb2)+G_getW(lb2), G_getPy(lb2)-G_getH(lb2)/2), GetTimeStrForFleetSlot(infoCfg.time), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3})

    local titleBg = G_addScale9Sp(self.infoLayer, ccp(self.dialogWidth/2, self.dialogHeight-155), "newUI_bkg6.png",CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-15, 30), {anchorCcp=ccp(0.5,1), childNum=1})

    G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg)/2), getlocal("spy_main_infoDesc"), G_getLS(20,16), G_getW(titleBg)-20,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

    local function displayBox()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        spyVoApi:showAllianceBoxDisplaySD(self.layerNum+1,self)
    end
    local iconSp = G_addSp(self.infoLayer, ccp(55, self.dialogHeight-285+40), "other_pIcon_spy_box.png", {layerNum=self.layerNum, touchNum=5, callFun=displayBox, anchorCcp=ccp(0.5, 0.5), childNum=1})

    G_addLb(self.infoLayer, ccp(G_getPx(iconSp)+G_getW(iconSp)/2-10, G_getPy(iconSp)-G_getH(iconSp)/2+20), getlocal("ac_double112018_lb4",{infoCfg.unionbox*100}), 19, {anchorCcp=ccp(1,0.5), childNum=3})
        
    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(110,G_getPy(iconSp))
    lineSp:setScaleX((80)/lineSp:getContentSize().width)
    lineSp:setRotation(90)
    self.infoLayer:addChild(lineSp,1)

    local rwdTb = FormatItem(infoCfg.reward, nil, true)
    G_addRewardListTableView(self.infoLayer,CCSizeMake(self.dialogWidth-125,80),ccp(120,self.dialogHeight-285),self.layerNum,rwdTb,{isShowFDJ=true,isShowNum=true,cellWidth=90,itemSpace=10})

    local infoData = spyVoApi:getBoxInfoData(self.infoIdx)
    local infoStatus, leftTime = spyVoApi:getInformationStatus(infoData)

    if infoStatus == 0 or infoStatus == 2 then
        local function clickHandler(tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if infoStatus == 0 then
                if spyVoApi:getSearchLeftNum() <=0 then
                    G_showTipsDialog(getlocal("backstage39112"))
                    do return end
                end
                local function operateCallBack()
                    self:initInformation()
                    if self.parent and self.parent.refreshUI then
                        self.parent:refreshUI()
                    end
                end
                spyVoApi:showSelectSpySD(self.layerNum+1,self,self.infoIdx,operateCallBack)
            else
                local function rCallBack()
                    if self.parent and self.parent.refreshUI then
                        self.parent:refreshUI()
                    end
                    self:close()
                end
                spyVoApi:spyReceive(rCallBack, self.infoIdx)
            end
        end
        local btnPic, btnName = "newUI_btn4.png", getlocal("strategyCenter_dispatch")
        if infoStatus == 2 then
            btnPic, btnName = "newUI_btn6.png", getlocal("daily_scene_get")
        end
        local btnItem, btnMenu = G_addBtn(self.infoLayer, self.layerNum, ccp(0, 0), btnName, btnPic,btnPic, clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=5})
        btnItem:setPosition(G_getW(self.infoLayer)/2,40)

        if infoStatus == 0 then
            G_addWrapLb(self.infoLayer, ccp(G_getPx(btnItem), G_getPy(btnItem)+G_getH(btnItem)/2+5), getlocal("spy_main_infoLimit",{spyVoApi:getSearchLeftNum(),spyVoApi:getCfg("searchtime")}), G_getLS(20,16), G_getW(self.infoLayer)-50,{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom",childNum=1, fColor=G_weakWarningColor})
        end
    elseif infoStatus == 1 then
        AddProgramTimer(self.infoLayer,ccp(G_getW(self.infoLayer)/2,40),211,222,GetTimeStrForFleetSlot(leftTime),"newUI_proBkg.png","newUI_pro.png",233,nil,nil,nil,20)
        self.barSp = tolua.cast(self.infoLayer:getChildByTag(211),"CCProgressTimer")
        self.barSp:setPercentage((infoCfg.time-leftTime)/infoCfg.time*100)
    end

    self.curStatus = infoStatus

    self.pauseTick = nil
end

function spyInfoStationSD:tick()
    if self:checkCanRefresh() == false then
        do return end
    end

    if self:checkLayerValid() == false then
        do return end
    end

    if self.pauseTick == true then
        do return end
    end

    if G_isNull(self.barSp) == false then
        if self.showType == 1 then
            local arrestStatus, arrestLeftTime = spyVoApi:getCurSpyArrestStatus(self.spyIdx)
            if self.curStatus == arrestStatus then
                local spyCfg = spyVoApi:getSpyCfg(self.spyIdx)
                self.barSp:setPercentage((spyCfg.time-arrestLeftTime)/spyCfg.time*100)
                local lb = tolua.cast(self.barSp:getChildByTag(222),"CCLabelTTF")
                if lb then
                    lb:setString(GetTimeStrForFleetSlot(arrestLeftTime))
                end
            else
                self:initSpy()
            end
        else
            local infoData = spyVoApi:getBoxInfoData(self.infoIdx)
            local infoStatus, leftTime = spyVoApi:getInformationStatus(infoData)
            if self.curStatus == infoStatus then
                local infoId = infoData[1]
                local infoCfg = spyVoApi:getCfg("box")[infoId]
                self.barSp:setPercentage((infoCfg.time-leftTime)/infoCfg.time*100)
                local lb = tolua.cast(self.barSp:getChildByTag(222),"CCLabelTTF")
                if lb then
                    lb:setString(GetTimeStrForFleetSlot(leftTime))
                end
            else
                self:initInformation()
            end
        end
    end

end

