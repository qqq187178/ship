
-- 北美绿洲重新绑定账号小界面
newBindAccountSD=newSmallDialog:new()

function newBindAccountSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.username = ""
    nc.password = ""
    nc.passwordAgain = ""
    nc.refreshListener = nil
    nc.isBind = playerVoApi:checkUsAccountIsRebind()

    return nc
end

function newBindAccountSD:dispose()
    -- eventDispatcher:removeEventListener("msg.rebind.pushBack",self.refreshListener)
end

function newBindAccountSD:initOtherParams(params)

end

function newBindAccountSD:initContent()

    local topDescLb = G_addWrapLb(self.contentBg, ccp(self.conW/2,self.conH-100), getlocal("rebindAccountTopDesc"), G_getLS(20,16), self.conW-50, {fColor=ccc3(138,223,251),anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})

    if self.isBind == false then

        local rwdBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2, self.conH-200), "newUI_bkg9.png", CCRect(15, 15, 1, 1), CCSizeMake(self.conW-15, 180), {anchorCcp=ccp(0.5, 1), childNum=1})
        local rwdTitleBg = G_addSp(rwdBg, ccp(G_getW(rwdBg)/2, G_getH(rwdBg)), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
        G_addWrapLb(rwdTitleBg, getCenterPoint(rwdTitleBg), getlocal("super_weapon_challenge_reward_preview"), G_getLS(20,16), G_getW(rwdTitleBg)-60, {fColor=G_ColorWhite,anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})
        G_addWrapLb(rwdBg, ccp(G_getW(rwdBg)/2,10), getlocal("rebindAccountRewardPrompt"), G_getLS(20,16), G_getW(rwdBg)-50, {fColor=ccc3(154,231,145),anchorCcp=ccp(0.5, 0),lbType="center",lbTypeV="bottom",childNum=3})

        local rewardCfg = FormatItem(playerCfg.rebindReward.backReward, nil, true)
        local posXTb = G_getIconSequencePosx(2,G_getW(rwdBg)/4,G_getW(rwdBg)/2,4) 
        for k, v in pairs(rewardCfg) do
            G_addItem(rwdBg, self.layerNum, ccp(posXTb[k],G_getH(rwdBg)/2+5), 80, v, {anchorCcp=ccp(0.5,0.5),isShowNum=true})
        end

        local function editBoxCallBack1(fn,eB,str)
            if str==nil then
                str=""
            end
            if platCfg.platRayJoyAccountPrefix[G_curPlatName()]~=nil then
                self.username=platCfg.platRayJoyAccountPrefix[G_curPlatName()]["rj"]..str
            else
                self.username=str
            end
        end

        local function editBoxCallBack2(fn,eB,str)
            if str==nil then
                str=""
            end
            self.password=str
        end

        local function editBoxCallBack3(fn,eB,str)
            if str==nil then
                str=""
            end
            self.passwordAgain=str
        end

        local posYDiff = 60
        
        local fontLb1 = G_addWrapLb(self.contentBg, ccp(140, G_getPy(rwdBg)-G_getH(rwdBg)-40), getlocal("rebindAccountFont1"), G_getLS(22,18), 120, {fColor=G_ColorWhite,anchorCcp=ccp(1, 0.5),lbType="center",lbTypeV="center",childNum=3})
        local fontLb2 = G_addWrapLb(self.contentBg, ccp(G_getPx(fontLb1), G_getPy(fontLb1)-posYDiff), getlocal("rebindAccountFont2"), G_getLS(22,18), 120, {fColor=G_ColorWhite,anchorCcp=ccp(1, 0.5),lbType="center",lbTypeV="center",childNum=3})
        local fontLb3 = G_addWrapLb(self.contentBg, ccp(G_getPx(fontLb1), G_getPy(fontLb1)-posYDiff*2), getlocal("rebindAccountFont3"), G_getLS(22,18), 120, {fColor=G_ColorWhite,anchorCcp=ccp(1, 0.5),lbType="center",lbTypeV="center",childNum=3})

        local inputBg1 = G_addScale9Sp(self.contentBg, ccp(G_getPx(fontLb1)+10,G_getPy(fontLb1)), "newUI_bkg14.png", CCRect(49,16,2,2), CCSizeMake(300,40), {anchorCcp=ccp(0,0.5), childNum=3})
        local inputBg2 = G_addScale9Sp(self.contentBg, ccp(G_getPx(fontLb2)+10,G_getPy(fontLb2)), "newUI_bkg14.png", CCRect(49,16,2,2), CCSizeMake(300,40), {anchorCcp=ccp(0,0.5), childNum=3})
        local inputBg3 = G_addScale9Sp(self.contentBg, ccp(G_getPx(fontLb3)+10,G_getPy(fontLb3)), "newUI_bkg14.png", CCRect(49,16,2,2), CCSizeMake(300,40), {anchorCcp=ccp(0,0.5), childNum=3})

        local inputLb1 = GetTTFLabelWrap("",G_getLS(22,18),CCSizeMake(G_getW(inputBg1)-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        inputLb1:setAnchorPoint(ccp(0.5,0.5))
        inputLb1:setPosition(getCenterPoint(inputBg1))

        local inputLb2 = GetTTFLabelWrap("",G_getLS(22,18),CCSizeMake(G_getW(inputBg2)-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        inputLb2:setAnchorPoint(ccp(0.5,0.5))
        inputLb2:setPosition(getCenterPoint(inputBg2))

        local inputLb3 = GetTTFLabelWrap("",G_getLS(22,18),CCSizeMake(G_getW(inputBg3)-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        inputLb3:setAnchorPoint(ccp(0.5,0.5))
        inputLb3:setPosition(getCenterPoint(inputBg3))

        local customEditBox1 = customEditBox:new()
        local customEditBox2 = customEditBox:new()
        local customEditBox3 = customEditBox:new()
        customEditBox1:init(inputBg1,inputLb1,"newUI_bkg14.png",nil,-(self.layerNum-1)*20-6,30,editBoxCallBack1,nil,CCEditBox.kEditBoxInputModeUrl)
        customEditBox2:init(inputBg2,inputLb2,"newUI_bkg14.png",nil,-(self.layerNum-1)*20-6,12,editBoxCallBack2,CCEditBox.kEditBoxInputFlagPassword,CCEditBox.kEditBoxInputModeUrl)
        customEditBox3:init(inputBg3,inputLb3,"newUI_bkg14.png",nil,-(self.layerNum-1)*20-6,12,editBoxCallBack3,CCEditBox.kEditBoxInputFlagPassword,CCEditBox.kEditBoxInputModeUrl)

        if (G_curPlatName()=="9012001" and G_Version>=13) or (G_curPlatName()=="9012002" and G_Version>=26) then -- 北美最新包
            local function bindHandler()
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if G_checkRgameAccountValid(self.layerNum, true, self.username, self.password, self.passwordAgain) then
                    G_showLoginLoading(15,true)
                    G_rGameRebind(7,self.username,self.password)
                    G_tmpRebindUserName, G_tmpRebindPassWord = self.username, self.password
                    self:close()
                end
            end
            local btnItem, btnMenu = G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2,50), getlocal("rebindAccountBtn"), "newUI_btn4.png", "newUI_btn4.png", bindHandler, {anchorCcp=ccp(0.5,0.5),childNum=3})
        else
            G_addWrapLb( self.contentBg, ccp(G_getW(self.contentBg)/2,50), getlocal("rebindAccountTopDesc2"), G_t4, G_getW(self.contentBg)-50, {fColor=G_ColorRedFlower,anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})
        end

        -- local function clickOtherLogin(tag) 
        --     if not G_checkClickEnable() then
        --         do return end
        --     else
        --         base.setWaitTime = G_getCurDeviceMillTime()
        --     end
        --     PlayEffect(audioCfg.mouseClick)
        --     G_showLoginLoading(10,true)
        --     G_rGameRebind(tag-100)
        -- end
        -- local fbBtn = G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2-100,45), nil, "loginBtn_facebook.png", "loginBtn_facebook.png", clickOtherLogin, {tag=101,anchorCcp=ccp(0.5,0.5),childNum=3})
        -- local gleBtn = G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2+100,45), nil, "loginBtn_google.png", "loginBtn_google.png", clickOtherLogin, {tag=102,anchorCcp=ccp(0.5,0.5),childNum=3})
        -- if G_isIOS() == true then
        --     fbBtn:setPositionX(self.conW/2-150)
        --     gleBtn:setPositionX(self.conW/2)
        --     G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2+150,45), nil, "loginBtn_apple.png", "loginBtn_apple.png", clickOtherLogin, {tag=103,anchorCcp=ccp(0.5,0.5),childNum=3})
        -- end

    else
        self.dialogHeight = 450
        self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
        self.titleLb:setPosition(ccp(self.dialogWidth / 2,self.dialogHeight - 22.5))
        self.closeBtnItem:setPosition(self.dialogWidth - 30,self.dialogHeight - 23)
        self.contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight - 65))
        self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 50))
        topDescLb:setString(getlocal("rebindAccountTopDesc1"))
        topDescLb:setPositionY(G_getH(self.contentBg) - 150)
        G_addWrapLb( self.contentBg, ccp(G_getW(self.contentBg)/2,40), getlocal("accessory_bindOver"), G_t4, G_getW(self.contentBg)-50, {fColor=G_ColorEquipGreen,anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})
    end
end




