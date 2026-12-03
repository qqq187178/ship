-- 军团海域 军团核心科技
domainTechMainDialog=commonDialog:new()

function domainTechMainDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.tv = nil
    nc.tvNum = 0

    nc.cellWidth = G_VisibleSizeWidth
    nc.normalHeight = 155
    nc.expandIdx = {}
    nc.expandHeight = G_getLS(550,600)
    nc.expandIconBgTab = {}

    spriteController:addPlist("public/domainTech/domainTechImage.plist")
    spriteController:addTexture("public/domainTech/domainTechImage.pvr.ccz")

    spriteController:addPlist("public/nbSkill.plist")
    spriteController:addTexture("public/nbSkill.pvr.ccz")
	return nc
end

function domainTechMainDialog:dispose()

    eventDispatcher:removeEventListener("aGather.teamInfo.refresh",self.refreshListener)

    base:removeFromNeedRefresh(self)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
    
    spriteController:removePlist("public/domainTech/domainTechImage.plist")
    spriteController:removeTexture("public/domainTech/domainTechImage.pvr.ccz")

    spriteController:removePlist("public/nbSkill.plist")
    spriteController:removeTexture("public/nbSkill.pvr.ccz")
end

function domainTechMainDialog:initTableView()

    self.pauseTick = true

    self.upgradeTimerList = {}
    self.techList = domainTechVoApi:getDomainTechList()
    self.tvNum = SizeOfTable(self.techList)

    if self.tv==nil then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
        self.panelLineBg:setVisible(false)

        local propBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("domainTech_blueBorder.png",CCRect(14, 14, 2, 2),function()end)
        propBgSp:setContentSize(CCSize(G_VisibleSizeWidth-10,60))
        propBgSp:setAnchorPoint(ccp(0.5,1))
        propBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
        propBgSp:setTouchPriority(-(self.layerNum-1)*20-6)
        self.bgLayer:addChild(propBgSp,2)
        
        self.numLbList = {}
        local showPropList = FormatItem(domainTechVoApi:getConfig("allianceTechProps"))
        local propPosX,propPosY = 20,propBgSp:getContentSize().height/2
        local iconHeight = 50
        for k,v in pairs(showPropList) do
            local iconSp = G_getItemIcon(v,nil,true,self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,nil,true,nil,1)
            local iconScale = iconHeight/iconSp:getContentSize().height
            iconSp:setScale(iconScale)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(propPosX+(iconHeight+100)*(k-1),propPosY)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-7)
            propBgSp:addChild(iconSp)

            local numLb = GetTTFLabelWrap("x"..FormatNumber(allianceDomainVoApi:getResNum(v.key)),18,CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            numLb:setAnchorPoint(ccp(0,0.5))
            numLb:setPosition(iconSp:getPositionX()+iconHeight+10,iconSp:getPositionY())
            numLb:setTag(tonumber(RemoveFirstChar(v.key)))
            propBgSp:addChild(numLb)
            table.insert(self.numLbList, numLb)
        end

        local function showInfoHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local strTb = {
                getlocal("domainTech_aInfo1"),
                getlocal("domainTech_aInfo2",{domainTechVoApi:getConfig("allianceTechLimit")}),
                getlocal("domainTech_aInfo3"),
                getlocal("domainTech_aInfo4"),
            }
            tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("world_scene_info"),strTb,nil,23)
        end
        local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
        infoItem:setAnchorPoint(ccp(1,0.5))
        infoItem:setPosition(propBgSp:getContentSize().width-propPosX,propPosY)
        infoItem:setScale(0.9)

        local btnMenu = CCMenu:createWithItem(infoItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-7)
        propBgSp:addChild(btnMenu)

        local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),function()end)
        tvBg:setContentSize(CCSize(self.cellWidth,propBgSp:getPositionY()-propBgSp:getContentSize().height-5-25))
        tvBg:setAnchorPoint(ccp(0,0))
        tvBg:setPosition(0,25)
        tvBg:setOpacity(0)
        self.bgLayer:addChild(tvBg)

        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setPosition(0,0)
        self.tv:setMaxDisToBottomOrTop(50)
        tvBg:addChild(self.tv)
        
        local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(5, 5, 2, 2), function()end)
        topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        topForbidSp:setAnchorPoint(ccp(0.5, 0))
        topForbidSp:setPosition(tvBg:getContentSize().width/2,tvBg:getContentSize().height+5)
        topForbidSp:setVisible(false)
        tvBg:addChild(topForbidSp)

        base:addNeedRefresh(self)

        local function refreshListener(event,data)
            if data.sType==135 then -- 科技升级同步数据
                local promptStr = getlocal("domainTech_upgradePrompt"..(data.params.startFlag==1 and 1 or 2),{data.params.userName,domainTechVoApi:getTechNameStr(data.params.techKey),data.params.speedTimes})
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),promptStr,28)
                self:initTableView()
            end
        end
        self.refreshListener = refreshListener
        if(eventDispatcher:hasEventHandler("domainTech.aTechList.refresh",refreshListener)==false) then
            eventDispatcher:addEventListener("domainTech.aTechList.refresh",refreshListener)
        end
    else
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        if self.numLbList then
            for k, v in pairs(self.numLbList) do
                v:setString("x"..FormatNumber(allianceDomainVoApi:getResNum("r"..v:getTag())))
            end
        end
    end

    self.pauseTick = nil
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function domainTechMainDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum+4
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        if self.expandIdx["k"..idx]~=nil then
            tmpSize=CCSizeMake(self.cellWidth,self.expandHeight)
        else
            tmpSize=CCSizeMake(self.cellWidth,self.normalHeight)
        end
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if idx<self.tvNum then
            self:loadCCTableViewCell(cell,idx,self.refresh)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

--创建或刷新CCTableViewCell
function domainTechMainDialog:loadCCTableViewCell(cell,idx)

    local cellWidth = self.cellWidth
    local cellHeight = 0
    local expanded=false
    if self.expandIdx["k"..idx]==nil then
        expanded=false
    else
        expanded=true
    end
    if expanded then
        cellHeight = self.expandHeight
    else
        cellHeight = self.normalHeight
    end
    cell:setContentSize(CCSizeMake(cellWidth,cellHeight))

    local cellIdx = idx+1
    local techData = self.techList[cellIdx]
    local isMaxLv = false
    if techData.maxLv then
        isMaxLv = domainTechVoApi:getTechLevel(techData.tid)>=techData.maxLv and true or false
    end
    self.expandIconBgTab[tostring(cellIdx)] = {}

    local function cellClick(hd,fn,idx)
        self:cellClick(idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillBorder1.png", CCRect(79, 43, 1, 1),cellClick)
    backSprie:setContentSize(CCSizeMake(cellWidth-40,150))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setTag(1000+idx)
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:setPosition(cellWidth/2+5,cellHeight-3)
    cell:addChild(backSprie,1)

    local bgWidth = backSprie:getContentSize().width
    local bgHeight = backSprie:getContentSize().height

    local headLineSp = CCSprite:createWithSpriteFrameName("tender_cell_head_line_1.png")
    headLineSp:setAnchorPoint(ccp(1,0.5))
    headLineSp:setPosition(-5,bgHeight/2)
    headLineSp:setScale(bgHeight/headLineSp:getContentSize().height)
    backSprie:addChild(headLineSp)

    local techIconSp = domainTechVoApi:getIconSp(techData.tid,nil,true)
    techIconSp:setAnchorPoint(ccp(0,0.5))
    techIconSp:setPosition(ccp(20,bgHeight/2))
    backSprie:addChild(techIconSp)

    local techNameStr
    if techData.tid=="t1" then
        techNameStr = domainTechVoApi:getTechNameStr(techData.tid)
    else
        techNameStr = domainTechVoApi:getTechNameStr(techData.tid,domainTechVoApi:getTechLevel(techData.tid))
    end
    local techNameLb =GetTTFLabelWrap(techNameStr,G_t4,CCSizeMake(bgWidth-20-(techIconSp:getPositionX()+techIconSp:getContentSize().width+10),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    techNameLb:setAnchorPoint(ccp(0,1))
    techNameLb:setPosition(techIconSp:getPositionX()+techIconSp:getContentSize().width+15,techIconSp:getPositionY()+techIconSp:getContentSize().height/2)
    backSprie:addChild(techNameLb)

    if techData.tid=="t1" then -- 第一个为特殊技能，兑换公海币
        if domainTechVoApi:checkExchangeUnlock()==false then
            local exchangeUnlockLb = GetTTFLabelWrap(getlocal("domainTech_exchangeUnlockPrompt"),G_getLS(20,16),CCSizeMake(techNameLb:getContentSize().width-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            exchangeUnlockLb:setAnchorPoint(ccp(0,0))
            exchangeUnlockLb:setPosition(techNameLb:getPositionX(),techIconSp:getPositionY()-techIconSp:getContentSize().height/2)
            exchangeUnlockLb:setColor(G_ColorRedFlower)
            backSprie:addChild(exchangeUnlockLb)
        end
    else
        if isMaxLv==true then
            local isMaxPromptLb = GetTTFLabelWrap(getlocal("show_tip_maxlevel"),22,CCSizeMake(bgWidth-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            isMaxPromptLb:setAnchorPoint(ccp(0,0))
            isMaxPromptLb:setPosition(techNameLb:getPositionX(),techIconSp:getPositionY()-techIconSp:getContentSize().height/2)
            isMaxPromptLb:setColor(G_ColorRedFlower)
            backSprie:addChild(isMaxPromptLb)
        else
            local upLeftTime,upMaxTime = domainTechVoApi:getTechUpgradeLeftTime(techData.tid)
            if upLeftTime>=0 then
                local timerSpriteSp = AddProgramTimer(backSprie,ccp(techNameLb:getPositionX()+190,techIconSp:getPositionY()-techIconSp:getContentSize().height/2+25),11,12,GetTimeForItemStr(upLeftTime),"dailyTask3_barBg.png","dailyTask3_bar.png",13,1,1,nil,16,1)
                timerSpriteSp:setPercentage((upLeftTime/upMaxTime)*100)
                self.upgradeTimerList[techData.tid] = timerSpriteSp
                local timerSpriteLb = tolua.cast(timerSpriteSp:getChildByTag(12),"CCLabelTTF")
                timerSpriteLb:setPosition(timerSpriteLb:getPositionX(),timerSpriteLb:getPositionY()+20)
            else
                local timeSp = CCSprite:createWithSpriteFrameName("domainTech_time.png")
                timeSp:setAnchorPoint(ccp(0,0))
                timeSp:setPosition(techNameLb:getPositionX(),techIconSp:getPositionY()-techIconSp:getContentSize().height/2)
                backSprie:addChild(timeSp)

                local needTimeLb = GetTTFLabel(GetTimeStr(domainTechVoApi:getTechUpgradeNeedTime(techData.tid,domainTechVoApi:getTechLevel(techData.tid)+1)),22)
                needTimeLb:setAnchorPoint(ccp(0,0.5))
                needTimeLb:setPosition(timeSp:getPositionX()+timeSp:getContentSize().width+10,timeSp:getPositionY()+timeSp:getContentSize().height/2)
                backSprie:addChild(needTimeLb)
            end
        end
    end

    local addSp 
    if expanded==false then
        addSp=CCSprite:createWithSpriteFrameName("alienArms_arrow1.png")
    else
        addSp=CCSprite:createWithSpriteFrameName("alienArms_arrow2.png")
    end
    addSp:setAnchorPoint(ccp(1,0))
    addSp:setPosition(ccp(bgWidth-20,25))
    backSprie:addChild(addSp)

    if expanded==true then --显示展开信息
        local function touchHander()
        end
        local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(5, 5, 2, 2),function()end)
        exBg:setContentSize(CCSize(bgWidth-16,cell:getContentSize().height-backSprie:getContentSize().height-10+7))
        exBg:setAnchorPoint(ccp(0.5,1))
        exBg:setPosition(cellWidth/2+5,backSprie:getPositionY()-backSprie:getContentSize().height+7)
        exBg:setTag(2)
        cell:addChild(exBg)
        self:exbgCell(exBg,idx)
    end
end

-- 显示标准信息
function domainTechMainDialog:exbgCell(exBg,idx)

    local bgWidth = exBg:getContentSize().width
    local bgHeight = exBg:getContentSize().height

    local cellIdx = idx + 1
    local techData = self.techList[cellIdx]
    local isMaxLv = false
    if techData.maxLv then
        isMaxLv = domainTechVoApi:getTechLevel(techData.tid)>=techData.maxLv and true or false
    end

    local diffY = G_getLS(20,15)
    local posY = bgHeight - diffY

    local techDescLb =GetTTFLabelWrap(getlocal("domainTech_techDesc")..domainTechVoApi:getTechDescStr(techData.tid),G_getLS(20,16),CCSizeMake(bgWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    techDescLb:setAnchorPoint(ccp(0,1))
    techDescLb:setPosition(25,posY)
    exBg:addChild(techDescLb)

    posY = posY - techDescLb:getContentSize().height - diffY

    if techData.tid~="t1" and techData.tid~="t4" then

        local effectStr = getlocal("domainTech_upgradeEffect")
        local upgradeEffectLb = GetTTFLabelWrap(effectStr,G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        upgradeEffectLb:setAnchorPoint(ccp(0,1))
        upgradeEffectLb:setPosition(techDescLb:getPositionX(),posY)
        exBg:addChild(upgradeEffectLb)

        posY = posY - upgradeEffectLb:getContentSize().height - diffY

        local nowValueLb = GetTTFLabel(domainTechVoApi:getTechEffectStr(techData.tid,domainTechVoApi:getTechLevel(techData.tid)),20)
        nowValueLb:setAnchorPoint(ccp(0,0.5))
        nowValueLb:setPosition(upgradeEffectLb:getPositionX()+upgradeEffectLb:getContentSize().width,upgradeEffectLb:getPositionY()-upgradeEffectLb:getContentSize().height/2)
        exBg:addChild(nowValueLb)

        if isMaxLv==true then
            local maxSp = CCSprite:createWithSpriteFrameName("eliteShip_max.png")
            maxSp:setAnchorPoint(ccp(0,0.5))
            maxSp:setPosition(nowValueLb:getPositionX()+nowValueLb:getContentSize().width+20,nowValueLb:getPositionY())
            exBg:addChild(maxSp)
        else
            local arrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow.png")
            arrowSp:setAnchorPoint(ccp(0,0.5))
            arrowSp:setPosition(nowValueLb:getPositionX()+nowValueLb:getContentSize().width+10,nowValueLb:getPositionY())
            exBg:addChild(arrowSp)

            local nextValueLb = GetTTFLabel(domainTechVoApi:getTechEffectStr(techData.tid,domainTechVoApi:getTechLevel(techData.tid)+1),20)
            nextValueLb:setAnchorPoint(ccp(0,0.5))
            nextValueLb:setPosition(arrowSp:getPositionX()+arrowSp:getContentSize().width+10,nowValueLb:getPositionY())
            nextValueLb:setColor(G_ColorEquipGreen)
            exBg:addChild(nextValueLb)
        end
    end

    if isMaxLv==false then

        local headerBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
        headerBg:setAnchorPoint(ccp(0.5,1))
        headerBg:setPosition(bgWidth/2,posY)
        exBg:addChild(headerBg)

        posY = posY - 190 - diffY

        local needPropTitle = GetTTFLabelWrap(getlocal("newhero_break_through_mid_title"),G_getLS(20,16),CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        needPropTitle:setAnchorPoint(ccp(0.5,0.5))
        needPropTitle:setPosition(headerBg:getPositionX(),headerBg:getPositionY()-headerBg:getContentSize().height/2)
        exBg:addChild(needPropTitle)

        local propNeedTb = techData.tid=="t1" and techData.needProp or domainTechVoApi:getTechLevelCfg(techData.tid,domainTechVoApi:getTechLevel(techData.tid)+1)["needNums"]
        propNeedTb = FormatItem(propNeedTb)
        local propNeedNum = SizeOfTable(propNeedTb)
        local posXTb = G_getIconSequencePosx(2,150,bgWidth/2,propNeedNum)
        local iconHeight = 90
        local resOk = true
        local exchangeMaxNum = 99 -- 最高可以兑换几个
        for k,v in pairs(propNeedTb) do
            
            local iconSp,tmp,iconBgSp = G_getItemIcon(v,nil,true,self.layerNum+1)
            local iconScale = iconHeight/iconSp:getContentSize().height
            iconSp:setScale(iconScale)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(posXTb[k],headerBg:getPositionY()-headerBg:getContentSize().height-20-iconHeight/2)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            exBg:addChild(iconSp)

            if iconBgSp then
                table.insert(self.expandIconBgTab[tostring(cellIdx)],iconBgSp)
            end

            local resNum = allianceDomainVoApi:getResNum(v.key)
            local numLb = GetTTFLabelWrap(FormatNumber(resNum).."/"..FormatNumber(v.num),20,CCSizeMake(145,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            numLb:setAnchorPoint(ccp(0.5,1))
            numLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconHeight/2-5)--resNameLb:getPositionX(),resNameLb:getPositionY()-resNameLb:getContentSize().height-2)
            exBg:addChild(numLb)
            if resNum<v.num then
                numLb:setColor(G_ColorRedFlower)
                resOk = false
                exchangeMaxNum = 0
            else
                numLb:setColor(G_ColorEquipGreen)
                if techData.tid=="t1" then
                    local num = math.floor(resNum/v.num)
                    exchangeMaxNum = math.min(num,exchangeMaxNum)
                end
            end
        end

        local function operateHandler()
            PlayEffect(audioCfg.mouseClick)
            if domainTechVoApi:checkOpen(true)==false then
                do return end
            end
            -- 兑换公海币
            if techData.tid=="t1" then
                if domainTechVoApi:checkExchangeUnlock()==false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("domainTech_exchangeUnlockPrompt"),28)
                    do return end
                end
                -- 只有军团管理员才能开启升级
                if allianceVoApi:checkIsAllianceManager()==false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_allot_prompt"),28)
                    do return end
                end
                if exchangeMaxNum>0 then -- 可以兑换
                    local function selectNumCallBack(selectNum)
                        local needCostProp = G_clone(propNeedTb)
                        local costPropStr = ""
                        for k,v in pairs(needCostProp) do
                            costPropStr = costPropStr .. v.name.."x"..(v.num*selectNum)..","
                        end
                        local function confirm()
                            local function requestCallBack(fn,data)
                                local ret,sData=base:checkServerData(data)
                                if ret==true then
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                    domainTechVoApi:costAllianceDomainRes(propNeedTb)
                                    if callBack then
                                        callBack()
                                    end
                                end
                            end
                            socketHelper:domainTechExchange(requestCallBack,selectNum)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("equip_shopBuy",{costPropStr,getlocal("allianceDomain_money").."x"..(selectNum*domainTechVoApi:getTechEffect(techData.tid)).."?"}),nil,self.layerNum+1)
                    end
                    tenderVoApi:showSelectNumSmallDialog(self.layerNum+1,self,exchangeMaxNum,selectNumCallBack)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),28)
                end
            else
                -- 加速剩余时间
                local upLeftTime = domainTechVoApi:getTechUpgradeLeftTime(techData.tid)
                if upLeftTime>=0 then
                    local costProp = domainTechVoApi:getSpeedUpProp()
                    local function speedHandler(totalTimes,propTimes)
                        local function requestCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                armyGatherVoApi:syncData(135,{techKey=techData.tid, speedTimes=sData.data.speedNum, techQueue=domainTechVoApi:getAllianceTechQueue(techData.tid)})
                                if propTimes<=0 then
                                    local needGemsNum = domainTechVoApi:getConfig("speedGems") * totalTimes
                                    playerVoApi:setGems(playerVoApi:getGems()-needGemsNum)
                                else
                                    -- 扣除加速卡道具
                                    bagVoApi:useItemNumId(costProp.id,propTimes)
                                end
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                self:initTableView()
                            end
                        end
                        socketHelper:domainTechSpeedUp(requestCallBack,techData.tid,totalTimes,propTimes)
                    end

                    local function selectNumCallBack(selectTimes)
                        if selectTimes and selectTimes>0 then
                            local function confirm()
                                if domainTechVoApi:getSpeedUpPropLeftNum()>0 then -- 使用道具
                                    speedHandler(selectTimes,selectTimes)
                                else
                                    local needGemsNum = domainTechVoApi:getConfig("speedGems") * selectTimes
                                    if needGemsNum>playerVoApi:getGems() then
                                        GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+2,needGemsNum)
                                    else
                                        speedHandler(selectTimes,0)
                                    end
                                end
                            end
                            local promptStr
                            if domainTechVoApi:getSpeedUpPropLeftNum()>0 then
                                promptStr = getlocal("fireLand_aGather_speedUp",{selectTimes,costProp.name})
                            else
                                local needGemsNum = domainTechVoApi:getConfig("speedGems") * selectTimes
                                promptStr = getlocal("fireLand_aGather_speedUp",{needGemsNum,getlocal("gem")})
                            end
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),promptStr,nil,self.layerNum+1)
                        end
                    end
                    if domainTechVoApi:getSpeedUpPropLeftNum()>0 then
                        smallDialog:showUsePropsDialogWithSlider(self.layerNum+1,costProp.key,selectNumCallBack,domainTechVoApi:getSpeedUpMaxTimes(upLeftTime),true)
                    else
                        local showCost = {}
                        showCost.type = "gems"
                        showCost.icon = "IconGold.png"
                        showCost.topDesc = getlocal("domainTech_speedUpPrompt")
                        local function getPrice(num)
                            return num * domainTechVoApi:getConfig("speedGems")
                        end
                        showCost.getPrice = getPrice
                        tenderVoApi:showSelectNumSmallDialog(self.layerNum+1,self,domainTechVoApi:getSpeedUpMaxTimes(upLeftTime),selectNumCallBack,showCost,getlocal("domainTech_speedUpSelect"))
                    end
                else
                    -- 只有军团管理员才能开启升级
                    if allianceVoApi:checkIsAllianceManager()==false then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_allot_prompt"),28)
                        do return end
                    end
                    local function confirm()
                        local function requestCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                armyGatherVoApi:syncData(135,{techKey=techData.tid, techQueue=domainTechVoApi:getAllianceTechQueue(techData.tid), startFlag=1})
                                domainTechVoApi:costAllianceDomainRes(propNeedTb)
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                self:initTableView()
                            end
                        end
                        socketHelper:domainTechLevelUp(requestCallBack,techData.tid)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("domainTech_upgradePrompt"),nil,self.layerNum+1)
                end
            end
        end
        local btnStr
        if techData.tid=="t1" then
            btnStr = getlocal("code_gift")
        else
            -- 加速剩余时间
            local upLeftTime = domainTechVoApi:getTechUpgradeLeftTime(techData.tid)
            if upLeftTime>=0 then
                btnStr = getlocal("accelerateBuild")
                resOk = true
            else
                btnStr = getlocal("upgradeBuild")
            end
        end
        local operateItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png",operateHandler,11,btnStr,G_getLS(22,16))
        operateItem:setAnchorPoint(ccp(0.5,1))
        operateItem:setPosition(bgWidth/2, posY)
        operateItem:setEnabled(resOk)
        table.insert(self.expandIconBgTab[tostring(cellIdx)],operateItem)

        local operateMenu = CCMenu:createWithItem(operateItem)
        operateMenu:setPosition(0,0)
        operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        exBg:addChild(operateMenu)

        -- 核心限制器需要增加跳转按钮
        if techData.tid=="t4" then
            local function gotoHandler()
                G_closeAllCommonDialog()
                domainTechVoApi:showDomainTechPersonDialog(3)
            end
            local gotoItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png",gotoHandler,11,getlocal("domainTech_person"),G_getLS(22,16))
            gotoItem:setAnchorPoint(ccp(0.5,1))
            gotoItem:setPosition(bgWidth/4, posY)
            operateMenu:addChild(gotoItem)
            table.insert(self.expandIconBgTab[tostring(cellIdx)],gotoItem)

            operateItem:setPositionX(bgWidth * 3 / 4)
        end
    else
        local isMaxPromptLb = GetTTFLabelWrap(getlocal("show_tip_maxlevel"),25,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        isMaxPromptLb:setAnchorPoint(ccp(0.5,0.5))
        isMaxPromptLb:setPosition(bgWidth/2,posY-20)
        isMaxPromptLb:setColor(G_ColorRedFlower)
        exBg:addChild(isMaxPromptLb)
    end
end

--点击了cell或cell上某个按钮
function domainTechMainDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
            self.expandIdx["k"..(idx-1000)]=idx-1000
            self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
            if self.expandIconBgTab and self.expandIconBgTab[tostring(idx-1000+1)] then
                for k,v in pairs(self.expandIconBgTab[tostring(idx-1000+1)]) do
                    v:setVisible(false)
                end
            end
        end
    end
end

function domainTechMainDialog:tick()
    if self.pauseTick == true then
        do return end
    end
    -- 升级倒计时
    if self.upgradeTimerList then
        for k,v in pairs(self.upgradeTimerList) do
            local upLeftTime,upMaxTime = domainTechVoApi:getTechUpgradeLeftTime(k)
            if upLeftTime<=0 then
                self.pauseTick = true
                local function requestCallBack()
                    self:initTableView()
                end
                domainTechVoApi:requestInit(requestCallBack,true)
                do return end
            end
            if self.pauseTick == true then
                do return end
            end
            v:setPercentage((upLeftTime/upMaxTime)*100)
            local timerSpriteLb = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            if timerSpriteLb then
                if self.pauseTick == true then
                    do return end
                end
                timerSpriteLb:setString(GetTimeForItemStr(upLeftTime))
            end
        end
    end
end

