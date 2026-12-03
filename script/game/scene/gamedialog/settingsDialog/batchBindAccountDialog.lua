
-- 分批次领奖
batchBindAccountDialog=commonDialog:new()

function batchBindAccountDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/batchBind/batchBind")   
    nc.username = ""
    nc.password = ""
    nc.passwordAgain = ""
    nc.refreshListener = nil
    nc.isBind = playerVoApi:checkUsAccountIsRebind()

    return nc
end

function batchBindAccountDialog:dispose()

end

function batchBindAccountDialog:resetTab()
    self.panelLineBg:setVisible(false)
    local banner = G_addSp(self.bgLayer,ccp(0,G_SH - 185),"batch_bind_banner.png",{anchorCcp=ccp(0,0)})
    local topDescLb = G_addWrapLb(self.bgLayer, ccp(G_SW / 2,G_SH - 260), getlocal("rebindAccountTopDesc"), G_getLS(20,16), G_SW-20, {fColor=ccc3(138,223,251),anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})
    
    local offsetY = 502                 --奖励高度偏移
    local rwdNodeW = 162                --奖励节点高度
    local editNodeH = 122               --绑定账号节点高度
    local rewardBtnH = 85
    local rbgW,rbgH = 622,105         
    local rewardArr = {
        {cfg = playerCfg.rebindReward.backReward,title = "binding is available for claim"},
        {cfg = playerCfg.rebindReward.backReward2,title = "the reward will be renewed on May 31,and the bound ones can be claimed again"},
        {cfg = playerCfg.rebindReward.backReward3,title = "the reward will be renewed on June 5,and the bound ones can be claimed again"},
    }

    if G_is5x(1, 0)==0 then  --ipad
        offsetY = 359
        editNodeH = 70
        rewardBtnH = 35
        banner:setVisible(false)
        topDescLb:setPositionY(G_SH - 131)
        G_addSp(self.bgLayer,ccp(G_SW  / 2,250),"batch_bind_banner1.png",{anchorCcp=ccp(0.5,0.5)})
    end


    local y = G_SH - offsetY
    local batchBindKg = base.newBindSwitch or 0   --开关

    for i=1,3 do
        if i >= batchBindKg then
            local rwdNode = CCNode:create()
            rwdNode:setAnchorPoint(ccp(0,0))
            rwdNode:setContentSize(CCSizeMake(G_SW,rwdNodeW))
            rwdNode:setPosition(0,y)
            self.bgLayer:addChild(rwdNode)
            local tbg = G_addScale9Sp(rwdNode, ccp(0,G_getH(rwdNode)), "batch_bind_title_floor.png", CCRect(320, 18, 1, 1), CCSizeMake(G_SW,53), {anchorCcp=ccp(0, 1), childNum=1})
            local tzs = G_addSp(tbg,ccp(0,0),"batch_bind_title_zs.png",{anchorCcp=ccp(0,0)})
            G_addWrapLb(tbg, ccp(G_SW /2 + 20,G_getH(tbg) / 2), rewardArr[i].title, G_getLS(20,16),400, {fColor=G_ColorWhite,anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})
            
            --奖励列表
            local rwdBg = G_addScale9Sp(rwdNode, ccp(G_SW / 2,rbgH / 2), "newUI_bkg9.png", CCRect(15, 15, 1, 1), CCSizeMake(rbgW, rbgH), {anchorCcp=ccp(0.5, 0.5), childNum=1})
            local rewardCfg = FormatItem(rewardArr[i].cfg, nil, true)
            local posXTb = G_getIconSequencePosx(2,G_getW(rwdBg)/4,G_getW(rwdBg)/2,4) 
            for k, v in pairs(rewardCfg) do
                G_addItem(rwdBg, self.layerNum, ccp(posXTb[k],G_getH(rwdBg)/2), 80, v, {anchorCcp=ccp(0.5,0.5),isShowNum=true})
            end
            y = y - rwdNodeW - 2
        end
    end

    if self.isBind == false then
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

        local posYDiff = 50
        local editNode = CCNode:create()
        editNode:setAnchorPoint(ccp(0,0))
        editNode:setContentSize(CCSizeMake(G_SW,170))
        editNode:setPosition(0,editNodeH)
        self.bgLayer:addChild(editNode)

        local edBg = G_addScale9Sp(editNode, ccp(G_SW / 2,170 / 2), "newUI_bkg9.png", CCRect(15, 15, 1, 1), CCSizeMake(rbgW,170), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        
        local fontLb1 = G_addWrapLb(edBg, ccp(200,G_getH(edBg)-35), getlocal("rebindAccountFont1"), G_getLS(22,18), 120, {fColor=G_ColorWhite,anchorCcp=ccp(1, 0.5),lbType="center",lbTypeV="center",childNum=3})
        local fontLb2 = G_addWrapLb(edBg, ccp(G_getPx(fontLb1), G_getPy(fontLb1)-posYDiff), getlocal("rebindAccountFont2"), G_getLS(22,18), 120, {fColor=G_ColorWhite,anchorCcp=ccp(1, 0.5),lbType="center",lbTypeV="center",childNum=3})
        local fontLb3 = G_addWrapLb(edBg, ccp(G_getPx(fontLb1), G_getPy(fontLb1)-posYDiff*2), getlocal("rebindAccountFont3"), G_getLS(22,18), 120, {fColor=G_ColorWhite,anchorCcp=ccp(1, 0.5),lbType="center",lbTypeV="center",childNum=3})

        local inputBg1 = G_addScale9Sp(edBg, ccp(G_getPx(fontLb1)+10,G_getPy(fontLb1)), "newUI_bkg14.png", CCRect(49,16,2,2), CCSizeMake(300,40), {anchorCcp=ccp(0,0.5), childNum=3})
        local inputBg2 = G_addScale9Sp(edBg, ccp(G_getPx(fontLb2)+10,G_getPy(fontLb2)), "newUI_bkg14.png", CCRect(49,16,2,2), CCSizeMake(300,40), {anchorCcp=ccp(0,0.5), childNum=3})
        local inputBg3 = G_addScale9Sp(edBg, ccp(G_getPx(fontLb3)+10,G_getPy(fontLb3)), "newUI_bkg14.png", CCRect(49,16,2,2), CCSizeMake(300,40), {anchorCcp=ccp(0,0.5), childNum=3})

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

        if (G_curPlatName()=="9012001" and G_Version>=13) or (G_curPlatName()=="9012002" and G_Version>=26) or (G_curPlatName()=="9012007" and G_Version>=26) then -- 北美最新包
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
            local btnItem, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW / 2,85), getlocal("rebindAccountBtn"), "newUI_btn4.png", "newUI_btn4.png", bindHandler, {anchorCcp=ccp(0.5,0.5),childNum=3})
        else
            G_addWrapLb( self.bgLayer, ccp(G_getW(self.bgLayer)/2,50), getlocal("rebindAccountTopDesc2"), G_t4, G_getW(self.bgLayer)-50, {fColor=G_ColorRedFlower,anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})
        end
    else
        local function getRewardBack() 
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    FormatItem2(rewardArr[batchBindKg].cfg, true, true)
                    self:refreshGetRewardBtn()
                end
            end
            socketHelper:rebindGetReward(requestCallBack)
        end
        local getRewardbtn, btnMenu,getRewardbtnLb= G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW / 2,rewardBtnH), getlocal("daily_scene_get"), "newUI_btn4.png", "newUI_btn4.png", getRewardBack, {anchorCcp=ccp(0.5,0.5),childNum=3})
        self.getRewardbtn = getRewardbtn
        self.getRewardbtnLb = getRewardbtnLb
        self:refreshGetRewardBtn()
    end
end

function batchBindAccountDialog:refreshGetRewardBtn()
    local isGet = false
    local us = base.us
    local batchBindKg = base.newBindSwitch or 0
    if type(us) == "table" and SizeOfTable(us) > 0 then
        for key, value in pairs(us) do
            if value == batchBindKg then
                isGet = true
            end
        end
    end
    if isGet then      --已经领取
        self.getRewardbtn:setEnabled(false)
        self.getRewardbtnLb:setString(getlocal("activity_hadReward"))
    else
        self.getRewardbtn:setEnabled(true)
        self.getRewardbtnLb:setString(getlocal("daily_scene_get"))
    end
end




