
-- 异星战略 分支属性
alienArmsBranchDialog=commonDialog:new()

function alienArmsBranchDialog:new(armsType,equipPos,closeCallBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.armsType = armsType -- 系别
    nc.equipPos = equipPos -- 非空则为镶嵌界面，空为升级界面

    nc.operateFlag = false
    nc.closeCallBack = closeCallBack
    return nc
end

function alienArmsBranchDialog:initTableView()

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("alienArms_branchInfo_1"),getlocal("alienArms_branchInfo_2"),getlocal("alienArms_branchInfo_3"),getlocal("alienArms_branchInfo_4")," ",getlocal("alienArms_branchInfo_5"),}
        local strTb1 = alienArmsVoApi:getBranchMaxLvStr(self.armsType)
        for k,v in pairs(strTb1) do
            table.insert(strTb,v)
        end
        table.insert(strTb," ")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0,0.5))
    infoItem:setPosition(30,G_VisibleSizeHeight-120)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(infoMenu)

    local maxLvDescLb  = GetTTFLabel(getlocal("alienArms_branchMaxLvDesc"),G_getLS(G_t4,16))
    maxLvDescLb:setAnchorPoint(ccp(0,0.5))
    maxLvDescLb:setPosition(infoItem:getPositionX()+infoItem:getContentSize().width+10,infoItem:getPositionY())
    self.bgLayer:addChild(maxLvDescLb)

    local maxLvLb  = GetTTFLabel(alienArmsVoApi:getBranchMaxLv(self.armsType),G_getLS(G_t5,16))
    maxLvLb:setAnchorPoint(ccp(0,0.5))
    maxLvLb:setPosition(maxLvDescLb:getPositionX()+maxLvDescLb:getContentSize().width+2,maxLvDescLb:getPositionY())
    self.bgLayer:addChild(maxLvLb)

    local propCostCfg = alienArmsCfg.main.branchReset
    propCostCfg = FormatItem(propCostCfg)
    propCostCfg = propCostCfg[1]
    self.propCostKey = propCostCfg.key
    local propCostIcon = G_getItemIcon(propCostCfg,50,false,self.layerNum+1)
    propCostIcon:setAnchorPoint(ccp(0,0.5))
    propCostIcon:setPosition(G_VisibleSizeWidth-180,maxLvDescLb:getPositionY())
    self.bgLayer:addChild(propCostIcon)

    self.propCostNumLb = GetTTFLabel(FormatNumber(alienArmsVoApi:getResNumFromBg(self.propCostKey)),G_getLS(G_t5,16))
    self.propCostNumLb:setAnchorPoint(ccp(0,0.5))
    self.propCostNumLb:setPosition(propCostIcon:getPositionX()+50+10,maxLvDescLb:getPositionY())
    self.bgLayer:addChild(self.propCostNumLb)

    local posY1,posY2 = 155,30
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-posY1)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-posY1-posY2))

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    self.cellWidth = G_VisibleSizeWidth-50
    self.cellHeight = 200
    self.sidList = alienArmsVoApi:getBranchSidList(self.armsType)
    self.tvNum = SizeOfTable(self.sidList)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-posY1-posY2-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(25,posY2+5))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-posY1)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,posY2)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

end

function alienArmsBranchDialog:refreshTv()

    self.sidList = alienArmsVoApi:getBranchSidList(self.armsType)
    self.tvNum = SizeOfTable(self.sidList)

    if self.propCostNumLb and self.propCostKey then
        self.propCostNumLb:setString(FormatNumber(alienArmsVoApi:getResNumFromBg(self.propCostKey)))
    end

    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienArmsBranchDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx+1
        -- 属性id 前面加上"s"就是key
        local sid = self.sidList[index]
        local branchCfg = alienArmsVoApi:getArmsCfg(sid)
        if branchCfg then

            local function cellClick(hd,fn,idx)

            end
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),cellClick)
            backSprie:setContentSize(CCSizeMake(self.cellWidth-5,self.cellHeight-5))
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setTag(1000+idx)
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setPosition(self.cellWidth/2,self.cellHeight/2)
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            local iconBgSp=CCSprite:createWithSpriteFrameName(alienArmsVoApi:getArmsIconBgPicName(sid))
            iconBgSp:setAnchorPoint(ccp(0,1))
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                iconBgSp:setPosition(20,bgHeight-15)
            else
                iconBgSp:setPosition(20,bgHeight-30)
            end
            backSprie:addChild(iconBgSp)

            local iconSp=CCSprite:createWithSpriteFrameName(alienArmsVoApi:getArmsIconPicName(sid))
            iconSp:setPosition(getCenterPoint(iconBgSp))
            iconBgSp:addChild(iconSp,1)

            local equipType,equipPos = alienArmsVoApi:getBranchEquipPos(sid) -- 当前选中属性是否已镶嵌
            if equipType and equipPos then
                local equipFlagSp=CCSprite:createWithSpriteFrameName("medal_equipedIcon.png")
                equipFlagSp:setAnchorPoint(ccp(0.5,0.5))
                equipFlagSp:setPosition(3,iconBgSp:getContentSize().height-2)
                equipFlagSp:setScale(1.15)
                iconBgSp:addChild(equipFlagSp,2)
            end

            local level = alienArmsVoApi:getArmsLevel(sid)
            local nameStr = alienArmsVoApi:getArmsName(sid).." "..G_LV()..level
            local nameLb = GetTTFLabelWrap(nameStr,G_getLS(G_t4,16),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(iconBgSp:getPositionX()+iconBgSp:getContentSize().width+15,iconBgSp:getPositionY())
            backSprie:addChild(nameLb)

            local posX = nameLb:getPositionX()
            local posY = nameLb:getPositionY()-nameLb:getContentSize().height-10
            for k,v in pairs(branchCfg.attType) do

                local buffCfg = buffEffectCfg[v]

                local buffNameLb  = GetTTFLabel(getlocal(buffCfg.name),G_getLS(G_t5,16))
                buffNameLb:setAnchorPoint(ccp(0,1))
                buffNameLb:setPosition(posX,posY)
                backSprie:addChild(buffNameLb)

                local valueStr = alienArmsVoApi:getArmsAttValue(sid,level,k)
                local valueLb  = GetTTFLabel(alienArmsVoApi:getBuffValueStr(v,valueStr),G_getLS(G_t5,16))
                valueLb:setAnchorPoint(ccp(0,0.5))
                valueLb:setPosition(posX+buffNameLb:getContentSize().width+5,buffNameLb:getPositionY()-buffNameLb:getContentSize().height/2)
                backSprie:addChild(valueLb)

                if k%2==0 then
                    posX = valueLb:getPositionX() + valueLb:getContentSize().width + 30
                    posY = nameLb:getPositionY()-nameLb:getContentSize().height-10
                else
                    posY = posY - buffNameLb:getContentSize().height - 5
                end
            end

            local descLb = GetTTFLabelWrap(alienArmsVoApi:getArmsDesc(sid),G_getLS(G_t5,16),CCSizeMake(bgWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            descLb:setAnchorPoint(ccp(0,1))
            descLb:setPosition(iconBgSp:getPositionX(),iconBgSp:getPositionY()-iconBgSp:getContentSize().height-10)
            backSprie:addChild(descLb) 
        
            local btnMenu = CCMenu:create()
            if self.equipPos~=nil then
                local equipSid = alienArmsVoApi:getBranchEquipSid(self.armsType,self.equipPos)
                local operateIdx = 1 -- 1=镶嵌 2=更换 3=卸下 4=卸下（无法点击）
                if equipType==nil and equipPos==nil then -- 当前选中属性未镶嵌
                    if equipSid~=0 then -- 此槽位有镶嵌了
                        operateIdx = 2
                    end
                else -- 当前选中属性已镶嵌
                    operateIdx = 4
                    if equipType==self.armsType and equipPos==self.equipPos then
                        operateIdx = 3
                    end
                end
                local function operateHandler()
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        if level<=0 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienArms_branch_equipPrompt"),28)
                            do return end
                        end
                        local function confirm()
                            local function operateCallBack(fn,data)
                                local ret,sData = base:checkServerData(data)
                                if ret==true then
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                    self.operateFlag = true
                                    self:refreshTv()
                                end
                            end
                            if operateIdx==3 then
                                socketHelper:alienArmsBranchTakeOff(operateCallBack,self.armsType,self.equipPos)
                            else
                                if level<=0 then
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30057"),28)
                                    do return end
                                end
                                socketHelper:alienArmsBranchEquip(operateCallBack,self.armsType,sid,self.equipPos)
                            end
                        end
                        local propCostCfg = alienArmsCfg.main.branchReset
                        propCostCfg = FormatItem(propCostCfg)
                        propCostCfg = propCostCfg[1]
                        if operateIdx==2 then
                            local equipNameStr = alienArmsVoApi:getArmsName(equipSid).." "..G_LV()..alienArmsVoApi:getArmsLevel(equipSid)
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("alienArms_replace_prompt",{propCostCfg.num,propCostCfg.name,equipNameStr,nameStr}),nil,self.layerNum+1)
                        elseif operateIdx==3 then
                            local equipNameStr = alienArmsVoApi:getArmsName(equipSid).." "..G_LV()..alienArmsVoApi:getArmsLevel(equipSid)
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("alienArms_replace_prompt1",{propCostCfg.num,propCostCfg.name,equipNameStr}),nil,self.layerNum+1)
                        else
                            confirm()
                        end
                    end
                end
                local operateItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",operateHandler,nil,getlocal("alienArms_branchOperate"..operateIdx),27)
                operateItem:setAnchorPoint(ccp(1,0.5))
                operateItem:setScale(0.85)
                operateItem:setPosition(bgWidth-20,iconBgSp:getPositionY()-iconBgSp:getContentSize().height/2)

                if operateIdx==4 then
                    operateItem:setEnabled(false)
                end

                btnMenu:addChild(operateItem)
            else

                local function upgradeHandler()
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function closeCallBack()
                            self.operateFlag = true
                            self:refreshTv()
                        end
                        alienArmsVoApi:showUpgradeSmallDialog(self.layerNum+1,self,sid,closeCallBack)
                    end
                end
                local upgradeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",upgradeHandler,nil,getlocal("upgradeBuild"),27)
                upgradeItem:setAnchorPoint(ccp(1,0.5))
                upgradeItem:setScale(0.85)
                upgradeItem:setPosition(bgWidth-20,iconBgSp:getPositionY()-iconBgSp:getContentSize().height/2)

                btnMenu:addChild(upgradeItem)
            end

            btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            btnMenu:setPosition(ccp(0,0))
            backSprie:addChild(btnMenu)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function alienArmsBranchDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function alienArmsBranchDialog:dispose()

    G_displayAllCommonDialog()
    if self.operateFlag==true and self.closeCallBack then
        self.closeCallBack()
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
