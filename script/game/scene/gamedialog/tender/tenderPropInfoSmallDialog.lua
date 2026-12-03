-- 超时空补给舰 补给品信息
tenderPropInfoSmallDialog=smallDialog:new()
function tenderPropInfoSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 550
    nc.dialogHeight = 750

    G_ap("public/allianceDomain/allianceDomainImage2")

    return nc
end

function tenderPropInfoSmallDialog:init(layerNum,parent,propIdx,display,propInfo)
        
    local propData = nil
    if propIdx then
        propData = tenderVoApi:getPropDataFromList(propIdx)
    end
    if propInfo then
        propData = propInfo
    end
    if propData==nil then
        print("propData is nil",propIdx)
        do return end
    end
    local propKey = propData[1]
    local propAttValue = propData[2]
    local propSkillKey = propData[3]
    local tenderPropCfg = tenderVoApi:getPropCfg(propKey)
    local attTb = tenderVoApi:getTenderPropAtt(propKey,propAttValue)
    local newNum = tenderVoApi:bin2Dec(attTb)
    local attNum = SizeOfTable(attTb)

    self.dialogHeight = 80+100+35+math.ceil(attNum/2)*60+170+50*3.5

    self.layerNum=layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("playerInfo"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
    dialogBg:addChild(titleLb)

    if tenderPropCfg then

        local iconSp = CCSprite:createWithSpriteFrameName(tenderPropCfg.icon)
        iconSp:setAnchorPoint(ccp(0,1))
        iconSp:setPosition(25,self.dialogHeight-80)
        dialogBg:addChild(iconSp,2)

        local iconBgSp = CCSprite:createWithSpriteFrameName(tenderPropCfg.iconbg)
        iconBgSp:setAnchorPoint(ccp(0.5,0.5))
        iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2,iconSp:getPositionY()-iconSp:getContentSize().height/2)
        dialogBg:addChild(iconBgSp,1)

        local nameLb = GetTTFLabelWrap(getlocal(tenderPropCfg.name),G_t11,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY())
        nameLb:setColor(G_tenderPropColor[tenderPropCfg.color] or G_ColorWhite)
        dialogBg:addChild(nameLb)

        local weightLb = GetTTFLabelWrap(getlocal("tender_prop_weight",{tenderPropCfg.supWeight}),G_t11,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        weightLb:setAnchorPoint(ccp(0,0.5))
        weightLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2)
        dialogBg:addChild(weightLb)

        local strengLb = GetTTFLabelWrap(getlocal("alliance_boss_degree",{tenderVoApi:getPropBuffStrength(propData)}),G_t11,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        strengLb:setAnchorPoint(ccp(0,0.5))
        strengLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height)
        dialogBg:addChild(strengLb)

        --下部分
        local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png", CCRect(9, 9, 2, 2), function()end)
        contentBg:setAnchorPoint(ccp(0.5,0))
        contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-80-iconSp:getContentSize().height-35-100))
        contentBg:setPosition(ccp(self.dialogWidth / 2, 100))
        self.bgLayer:addChild(contentBg)

        local bgWidth = contentBg:getContentSize().width
        local bgHeight = contentBg:getContentSize().height

        local posY = bgHeight-15

        local requireBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
        requireBg:setAnchorPoint(ccp(0.5,1))
        requireBg:setPosition(ccp(bgWidth/2,posY))
        contentBg:addChild(requireBg)

        local requireTitle = GetTTFLabel(getlocal("tender_prop_enlarge"),20)
        requireTitle:setAnchorPoint(ccp(0.5,0.5))
        requireTitle:setPosition(getCenterPoint(requireBg))
        requireBg:addChild(requireTitle)

        posY = posY - requireBg:getContentSize().height - 25
        for index=0,(math.ceil(attNum/2)-1) do
            for k=1,2 do
                local attKey = attTb[2*index+k]
                if attKey then
                    local cfg = tenderVoApi:getBuffEffectCfgByAttKey(attKey)
                    if cfg then
                        local iconSp = CCSprite:createWithSpriteFrameName(cfg.icon)
                        local iconScale = 50/iconSp:getContentSize().height
                        iconSp:setScale(iconScale)
                        iconSp:setAnchorPoint(ccp(0.5,1))
                        iconSp:setPosition(60+(k-1)*(bgWidth/2-25),posY-index*60)
                        contentBg:addChild(iconSp)

                        local attNameLb = GetTTFLabelWrap(getlocal(cfg.name),20,CCSizeMake((bgWidth-180)/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        attNameLb:setAnchorPoint(ccp(0,1))
                        attNameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale/2+5,iconSp:getPositionY())
                        contentBg:addChild(attNameLb)

                        local attValueLb = GetTTFLabelWrap(("*"..tenderPropCfg.attMul),20,CCSizeMake((bgWidth-180)/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                        attValueLb:setAnchorPoint(ccp(0,0))
                        attValueLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale/2+5,iconSp:getPositionY()-iconSp:getContentSize().height*iconScale)
                        contentBg:addChild(attValueLb)
                    end
                end
            end
        end

        posY = posY - 65 - (math.ceil(attNum/2)-1)*60

        requireBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
        requireBg:setAnchorPoint(ccp(0.5,1))
        requireBg:setPosition(ccp(bgWidth/2,posY))
        contentBg:addChild(requireBg)

        requireTitle = GetTTFLabel(getlocal("skillTab"),20)
        requireTitle:setAnchorPoint(ccp(0.5,0.5))
        requireTitle:setPosition(getCenterPoint(requireBg))
        requireBg:addChild(requireTitle)

        posY = posY - requireBg:getContentSize().height - 15

        if tenderPropCfg.color>1 then

            local skillCfg = tenderVoApi:getSkillCfg(propSkillKey)
            if skillCfg then
                local iconSp = CCSprite:createWithSpriteFrameName(skillCfg.icon)
                iconSp:setAnchorPoint(ccp(0,1))
                iconSp:setPosition(25,posY)
                contentBg:addChild(iconSp,2)

                local skillNameStr,skillDescStr = tenderVoApi:getSkillNameAndDesc(propSkillKey)
                
                local skillNameLb = GetTTFLabelWrap(skillNameStr,20,CCSizeMake(bgWidth-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                skillNameLb:setAnchorPoint(ccp(0,1))
                skillNameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY())
                contentBg:addChild(skillNameLb)

                local skillDescLb = G_LabelTableView(CCSizeMake(bgWidth-150,75),skillDescStr,20,kCCTextAlignmentLeft)
                skillDescLb:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
                skillDescLb:setMaxDisToBottomOrTop(30)
                skillDescLb:setAnchorPoint(ccp(0,0))
                skillDescLb:setPosition(skillNameLb:getPositionX(),10)
                contentBg:addChild(skillDescLb)
            end
        else
            local noSkillLb=GetTTFLabelWrap(getlocal("alliance_info_content"),22,CCSizeMake(bgWidth-70,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            noSkillLb:setAnchorPoint(ccp(0.5,0.5))
            noSkillLb:setPosition(bgWidth/2,posY-20)
            contentBg:addChild(noSkillLb,2)
        end
    end

    if display~=true then

        local function closeAndRefreshFunc()
            self:close()
            eventDispatcher:dispatchEvent("tender.bag.refresh",{index=1})
        end

        local function saleHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local saleTb = {propData}
            local function onSale(reward)
                local function requestCallBack()
                    if reward then
                        G_showRewardTip(reward)
                    end
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_prop_sale_ok"),28)
                end
                tenderVoApi:requestPropSale(requestCallBack,propIdx,propKey)
            end
            tenderVoApi:showSaleRewardDialog(saleTb,self.layerNum + 1,onSale)
            closeAndRefreshFunc()
        end
        local saleItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",saleHandler,nil,getlocal("decompose"),26)
        saleItem:setAnchorPoint(ccp(0.5,0.5))
        saleItem:setPosition(self.dialogWidth/4+20,50)
        saleItem:setScale(0.8)

        local function useHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function requestCallBack()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_prop_used_ok"),28)
                closeAndRefreshFunc()
                eventDispatcher:dispatchEvent("tender.buff.refresh")

                -- 补给品使用打点
                local events={}
                events["tender_use_prop_color_"..tenderPropCfg.color] = {type=1}
                for k,v in pairs(attTb) do
                    events["tender_use_prop_att_"..v] = {type=1}
                end
                if propSkillKey~=nil and propSkillKey~=0 then
                    events["tender_use_prop_skill_"..propSkillKey] = {type=1}
                end
                statisticsHelper:behaviorEvents(events)
            end
            
            if tenderVoApi:getUsedPropData()==nil then
                tenderVoApi:requestPropUse(requestCallBack,propIdx,propKey)
            else
                local function okHandler()
                    tenderVoApi:requestPropUse(requestCallBack,propIdx,propKey)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("tender_propBuff_prompt"),nil,self.layerNum+1)
            end
        end
        local useItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",useHandler,nil,getlocal("use"),26)
        useItem:setAnchorPoint(ccp(0.5,0.5))
        useItem:setPosition(self.dialogWidth/4*3-20,50)
        useItem:setScale(0.8)

        local function shareHandler()
            PlayEffect(audioCfg.mouseClick)
            
            local function sendMessage(channelType,sendType)
                local sender=playerVoApi:getUid()
                local senderName=playerVoApi:getPlayerName()
                local message=getlocal("tender_share_title",{getlocal(tenderPropCfg.name)})
                local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
                params["tenderProp"] = propData
                chatVoApi:sendChatMessage(sendType,sender,senderName,0,"",params)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),28)
            end

            --装备分享
            local hasAlliance=allianceVoApi:isHasAlliance()
            if hasAlliance==false then
                sendMessage(1,1)
            else
                local function sendReportHandle(tag,object)
                    base.lastSendTime=base.serverTime
                    local channelType = tag or 1
                    local aid=playerVoApi:getPlayerAid()
                    if channelType==1 then
                        sendMessage(1,1)
                    elseif aid then
                        sendMessage(channelType,aid+1)
                    end
                end
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,sendReportHandle)
            end
        end
        local shareItem=GetButtonItem("rebel_shareBtn.png","rebel_shareBtn_down.png","rebel_shareBtn_down.png",shareHandler)
        shareItem:setAnchorPoint(ccp(1,0.5))
        shareItem:setPosition(self.dialogWidth-25,self.dialogHeight-130)

        local btnMenu=CCMenu:createWithItem(saleItem)
        btnMenu:addChild(useItem)
        btnMenu:addChild(shareItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        dialogBg:addChild(btnMenu)
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function tenderPropInfoSmallDialog:tick()
end

function tenderPropInfoSmallDialog:dispose()

    self = nil

    G_rp("public/allianceDomain/allianceDomainImage2")

end




