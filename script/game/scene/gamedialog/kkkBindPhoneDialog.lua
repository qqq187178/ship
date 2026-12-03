
-- 新版3k绑定手机号界面
kkkBindPhoneDialog=commonDialog:new()

function kkkBindPhoneDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self


    return nc
end

function kkkBindPhoneDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rj("public/defenceEnemy/acDE_tab2_botBg.jpg")
    G_rj("public/kkkBindNew_topBg.jpg")
end

function kkkBindPhoneDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self:initContent()
end

function kkkBindPhoneDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/kkkBindNew_topBg.jpg", ccp(G_SW/2,G_SH-85), {noTouch=true, anchorCcp=ccp(0.5,1), childNum=0})
    G_addSp_noPlist(self.bgLayer, "public/defenceEnemy/acDE_tab2_botBg.jpg", ccp(G_SW/2,0), {anchorCcp=ccp(0.5,0), childNum=0})

    local fontSize = 22
    -- local timeLb = G_addLb(self.contentBg, ccp(25,G_SH-200), getlocal("alliance_event_time")..getlocal("armyUniform_maohao"), fontSize, {anchorCcp=ccp(0,1), childNum=3})
    -- local timeLb2 = G_addLb(self.contentBg, ccp(G_getPx(timeLb)+G_getW(timeLb),G_getPy(timeLb)-G_getH(timeLb)/2), getlocal("kkkBindNew_topDesc1"), fontSize, {anchorCcp=ccp(0,0.5), childNum=3, fColor=G_newColorBlue1})

    local descLb1 = G_addLb(self.contentBg, ccp(25,G_SH-210), getlocal("kkkBindNew_topDesc2"), fontSize, {anchorCcp=ccp(0,1), childNum=3,fColor=G_subTitleColor})
    local descLb2 = G_addWrapLb(self.contentBg, ccp(G_getPx(descLb1),G_getPy(descLb1)-G_getH(descLb1)-10), getlocal("kkkBindNew_topDesc3"), fontSize-2, 580, {anchorCcp=ccp(0,1), childNum=3})

    local titleBgSp = G_addSp(self.contentBg, ccp(G_SW/2, G_getPy(descLb2)-G_getH(descLb2)-20), "newUI_titleBkg1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1, scale = 1.5})
    
    G_addLb(titleBgSp, getCenterPoint(titleBgSp), getlocal("kkkBindNew_titleRwd"), 24, {anchorCcp=ccp(0.5,0.5), childNum=3, scale=1/1.5})

    G_addScale9Sp(self.contentBg, ccp(G_SW/2,G_getPy(titleBgSp)-G_getH(titleBgSp)*titleBgSp:getScale()-10), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(G_SW-20, 120), {layerNum=self.layerNum, touchNum=5, anchorCcp=ccp(0.5,1), childNum=1})  

    local rewardCfg = playerCfg.phoneget.backReward.reward
    local rewardTb = FormatItem(rewardCfg, nil, true)
    local posXTb = G_getIconSequencePosx(2,(G_SW-80)/#rewardTb,G_SW/2,#rewardTb)
    for k, v in pairs(rewardTb) do
        G_addItem(self.contentBg, self.layerNum, ccp(posXTb[k],G_getPy(titleBgSp)-G_getH(titleBgSp)*titleBgSp:getScale()-70), 80, v, {anchorCcp=ccp(0.5,0.5), isShowNum=true, touchNum=6, childNum=10})
    end

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if G_isBindPhone() == true then
            if playerVo.phone ~= 1 then -- 未奖励
                local function getRawardCallback(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        playerVo.phone=1
                        if sData.data and sData.data.reward then
                            FormatItem2(sData.data.reward,true,true,nil,self.bgLayer)
                        end
                        self:close()
                    end
                end
                socketHelper:drawBindPhoneAward(getRawardCallback)
            end
        else
            G_bindPhone()
            self:close()
        end
    end
    local btnPic = "newUI_btn5.png"
    local btnStr = getlocal("movgaBindEmail_bnt2")
    local clickFlag = true
    if G_isBindPhone() == true then
        if playerVo.phone == 1 then -- 已经领取奖励
            clickFlag = false
            btnStr = getlocal("activity_hadReward")
        else
            btnStr = getlocal("daily_scene_get")
            btnPic = "newUI_btn4.png"
        end
    end
    local btnItem = G_addBtn(self.contentBg, self.layerNum, ccp(G_SW/2, 80), btnStr, btnPic, btnPic, clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6})
    btnItem:setEnabled(clickFlag)
end

function kkkBindPhoneDialog:initTableView()
    
end