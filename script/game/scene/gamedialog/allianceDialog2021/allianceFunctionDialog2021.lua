-- 新军团功能界面
allianceFunctionDialog2021=commonDialog:new()

function allianceFunctionDialog2021:new(layerNum,parentDlg)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.parentDialog = parentDlg
    self.functionTb = nil
    
    self.redpointTb=nil
    self.listener=nil

    return nc
end

function allianceFunctionDialog2021:initFunctionTb()
    local function callBack1()
        if base.ifAllianceShopOpen==0 then

            do
                return
            end
        end
        allianceShopVoApi:showShopDialog(self.layerNum+1)
    end  

    local function callBack5()--退出军团
        local warType = allianceVoApi:checkIfInWar()
        if warType ~= nil then
            local warTypeStr = ""
            if warType == 1 then
                warTypeStr = getlocal("backstage27014")
            elseif warType == 2 then
                warTypeStr = getlocal("backstage27012")
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),warTypeStr,30)
            do return end
        end

        if base.defenceEnemy == 1 then
            if defenceEnemyVoApi:checkCanExitOrDelete(1) == false then  -- 抵抗叛军抵抗期内
                do return end
            end
        end
        
        if base.localWarSwitch==1 then
            if localWarVoApi:canQuitAlliance(1)==false then
                do return end
            end
        end
        if base.serverWarLocalSwitch==1 then
            if serverWarLocalVoApi:canQuitAlliance(1)==false then
                do return end
            end
        end
        if allianceDomainVoApi:checkDomainWarStartAndSignUp()==true then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("allianceDomain_war_error_exit"),nil,self.layerNum+1)
            do return end
        end
        -- 军团海域如果有采集部队，则无法退出军团
        local attackList = attackTankSoltVoApi:getAllAttackTankSlots()
        if attackList then
            for k,v in pairs(attackList) do
                if v.type==9 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_quit_collect"),30)
                    do return end
                end
            end
        end
        if tonumber(allianceVoApi:getSelfAlliance().role)==2 and SizeOfTable(allianceMemberVoApi:getMemberTab())>1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_wufatuichuTip"),30)
            do
                return
            end
        else
            local quitType = 0
          
            local function leaveAlliance()
                if allianceVoApi:isInAllianceWar() then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("inAllianceWar"),30)

                    do
                        return
                    end
                end

                if attackTankSoltVoApi:getAllAttackTankSlotsHelpNum()>0 then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("haveTroopsInHelp"),nil,self.layerNum+1)
                    do return end
                end
                if helpDefendVoApi:isHasArrive() then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage8034"),true,self.layerNum+1)
                    do return end
                end
                -- 军团海域坐标
                local adPosX,adPosY
                if base.allianceDomainSwitch==1 then
                    adPosX,adPosY= allianceDomainVoApi:getAreaPos()
                end
                local function leaveAllianceCallBack(fn,data)
                    if base:checkServerData(data)==true then
                        -- allianceVoApi:clearSelfAlliance()--清空自己军团信息
                        allianceVoApi:clear()
                        allianceMemberVoApi:clear()--清空成员列表
                        allianceApplicantVoApi:clear()--清空
                        playerVoApi:clearAllianceData()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_tuichuTip"),30)

                        self:close()--关闭板子
                        self.parentDialog:close(true)
                        chatVoApi:sendUpdateMessage(5,{})
                        --socketHelper:chatServerLogout()
                        -- allianceVoApi:clearRankAndGoodList()--清空军团列表
                        worldScene:updateAllianceName()
                        -- 清理军团旗帜
                        if base.allianceFlagSwitch==1 then
                            allianceFlagVoApi:reset()
                        end
                        --helpDefendVoApi:clear()--清空协防
                        --工会活动刷新数据
                        activityVoApi:updateAc("fbReward")
                        activityVoApi:updateAc("allianceLevel")
                        activityVoApi:updateAc("allianceFight")

                        if quitType==1 and adPosX and adPosY then
                            worldScene:removeAllianceDomainRange(adPosX,adPosY)
                            -- 军团海域刷新
                            eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=adPosX,y=adPosY}})
                        end

                        allianceGiftVoApi:clear() -- 清空军团礼物数据
                    end
                end
                socketHelper:allianceQuit(allianceVoApi:getSelfAlliance().aid,nil,leaveAllianceCallBack)
            end
            if tonumber(allianceVoApi:getSelfAlliance().role)==2 and SizeOfTable(allianceMemberVoApi:getMemberTab())==1 then
                allianceSmallDialog:showOKDialog(leaveAlliance,getlocal("alliance_tuanzhangtuichuSureOK"),self.layerNum+1)
            else
                quitType = 1 -- 军团成员退出
                allianceSmallDialog:showOKDialog(leaveAlliance,getlocal("alliance_tuichuok"),self.layerNum+1)
            end
        end
    end

    local function callBack7()
        rebelVoApi:showMainDialog(self.layerNum+1)
    end

    self.functionTb={}
    
    local function showAllianceList()
        require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceDialogTab1New"
        local td=allianceDialogTab1New:new(self.layerNum+1,self.searchName)
        local tab
        if base.allianceDomainSwitch == 1 then
            tab = {getlocal("alliance_list_scene_list"),getlocal("allianceDomain_main")}
        end
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tab,nil,nil,getlocal("alliance_list_scene_list"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local function listClick()
        local function getListHandler(fn,data)
            if base:checkServerData(data)==true then
                showAllianceList()
                allianceVoApi:setLastListTime(base.serverTime)
            end
        end
        if allianceVoApi:getNeedGetList() or allianceVoApi:getRankOrGoodNum()==0 then
            socketHelper:allianceList(getListHandler,1)
        else
            showAllianceList()
        end
    end

    -- 军团列表
    local allianceListData = {icon="allianceImage2021_funIcon_allianceList.png",nameKey="alliance_list_scene_list",descKey="alliance_function_desc6",callBack=listClick,index=2}
    table.insert(self.functionTb,allianceListData)


    if base.isRebelOpen==1 then
        -- local iconName="rebelPic.png"
        -- if G_getBHVersion()==2 then
        --     CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banhao_change.plist")
        --     iconName = "rebelPic_banhao.png"
        -- end

        -- 海盗详情
        local rebData={icon="allianceImage2021_funIcon_rebel.png",nameKey="alliance_rebel_detail",descKey="alliance_function_desc7",callBack=callBack7,index=5}
        table.insert(self.functionTb,rebData)
    end

    -- 招贤纳士
    local function recruitmentHandler()
        local canFlag = allianceVoApi:checkIfCanRecruitment()
        if canFlag == 1 then
            local selfAlliance=allianceVoApi:getSelfAlliance()
            if selfAlliance and selfAlliance.aid then
                local function sureCallBack()
                    local message={key="alliance_re_msg"..math.random(1,4),param={selfAlliance.name}}
                    local paramTb={functionStr="alre",aid=selfAlliance.aid}
                    chatVoApi:sendSystemMessage(message,paramTb)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_recruitment_success"),30)
                end
                allianceVoApi:setRecritment(sureCallBack)
            end
        else
            if canFlag == 0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_recruitment_maxMsg"),30)
            elseif canFlag == -1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sgshape_five_error"),30)
            end
        end
    end

    local allianceRecruit = {icon="allianceImage2021_funIcon_recruit.png",nameKey="alliance_recruitment",descKey="alliance_function_desc6",callBack=recruitmentHandler,index=7}
    local alliance=allianceVoApi:getSelfAlliance()
    if alliance and (tostring(alliance.role)=="2") then
        table.insert(self.functionTb,allianceRecruit)
    end

    -- 退出军团
    local allianceQuitData = {icon="allianceImage2021_funIcon_quit.png",nameKey="alliance_scene_quit_alliance_title",descKey="alliance_quitDes",callBack=callBack5,index=8, btnStr = getlocal("alliance_scene_quit_alliance_title")}
    table.insert(self.functionTb,allianceQuitData)

    local function sortList(a,b)
        if a.index<b.index then
            return true
        end
        return false
    end
    table.sort(self.functionTb,sortList)
    self.redpointTb={}
end

--设置对话框里的tableView
function allianceFunctionDialog2021:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    self:initFunctionTb()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, self.bgLayer:getContentSize().height-130),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,30))
    self.bgLayer:addChild(self.tv)

    self.tv:setMaxDisToBottomOrTop(120)

    local function numTipRefresh(event,data)
        if self and self.redpointTb and data then
            local key=data.key
            if self.redpointTb[key] and self.refreshNumTips then
                self:refreshNumTips(key)
            end
        end
    end
    self.listener=numTipRefresh
    eventDispatcher:addEventListener("allianceFunction.numChanged",numTipRefresh)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function allianceFunctionDialog2021:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local funcNum = SizeOfTable(self.functionTb)
        return math.ceil(funcNum/4)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_SW,185)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellHeight = 185
        local btnY = 100
        local lbY = 30
        local oneRowNUm = 4
        local iconInterval = 40
        local iconWidth = (G_SW - 40 * (oneRowNUm + 1))/oneRowNUm
        local iconBeginX = iconInterval + iconWidth/2
        local lbColor = G_subTitleColor
        local fontSize = G_getLS(20, 16)


        for i = 1, 4 do
            local funcIndex = idx * oneRowNUm + i
            local iconX = iconBeginX + (i - 1) * (iconWidth + iconInterval)

            if self.functionTb[funcIndex] ~= nil then
                -- 图标
                local mIcon=nil
                if self.functionTb[funcIndex].icon=="mainBtnCheckpoint_Down.png" or self.functionTb[funcIndex].icon=="alliance_tip1.png" then
                    mIcon=CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    mIcon:setAnchorPoint(ccp(0.5, 0.5))
                    mIcon:setScale(iconWidth/78)
                    mIcon:setPosition(ccp(iconX, btnY))
                    cell:addChild(mIcon,1)
            
                    local mIcon2=CCSprite:createWithSpriteFrameName(self.functionTb[funcIndex].icon)
                    mIcon2:setScale(iconWidth/100)
                    mIcon2:setPosition(getCenterPoint(mIcon))
                    mIcon:addChild(mIcon2,2)
                else
                    mIcon=CCSprite:createWithSpriteFrameName(self.functionTb[funcIndex].icon)
                    mIcon:setAnchorPoint(ccp(0.5, 0.5))
                    mIcon:setPosition(ccp(iconX, btnY))
                    cell:addChild(mIcon,2)
                end

                if self.functionTb[funcIndex].iconbg then
                    local iconBgSp=CCSprite:createWithSpriteFrameName(self.functionTb[funcIndex].iconbg)
                    iconBgSp:setAnchorPoint(ccp(0.5, 0.5))
                    iconBgSp:setPosition(ccp(iconX, btnY))
                    cell:addChild(iconBgSp)
                end

                -- 文字
                local qualityLb=GetTTFLabelWrap(getlocal(self.functionTb[funcIndex].nameKey),fontSize,CCSizeMake(iconWidth + 30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                qualityLb:setAnchorPoint(ccp(0.5, 0.5))
                qualityLb:setPosition(ccp(iconX, lbY))
                qualityLb:setColor(lbColor)
                cell:addChild(qualityLb)

                -- 响应事件
                local function callFunc()
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        self.functionTb[funcIndex].callBack()
                    end
                end
                local touchSp = G_addScale9Sp(cell, ccp(iconX, btnY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(iconWidth, iconWidth), {anchorCcp=ccp(0.5, 0.5), childNum=3, opacity=0, callFun=callFunc, layerNum=self.layerNum, touchNum=3})

                -- 提示
                local key=self.functionTb[funcIndex].nameKey
                self.redpointTb[key]=G_addSp(touchSp, ccp(G_getW(touchSp) - 20, G_getH(touchSp)-15), "newNumBg.png", {anchorCcp=ccp(0, 0)})
                
                self:refreshNumTips(key)
            end
        end
       
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end


--用户处理特殊需求,没有可以不写此方法
function allianceFunctionDialog2021:doUserHandler()

end

function allianceFunctionDialog2021:tick()

end

function allianceFunctionDialog2021:refreshNumTips(nameKey)
    local function refreshTip(key)
        local count=0
        if key=="alliance_duplicate" then --军团副本
            -- local rewardCount,availableCount=allianceFubenVoApi:getFunbenRewards()
            -- count=availableCount
        elseif key=="alliance_scene_event_title" then --军团事件
            -- count=allianceVoApi:getUnReadEventNum()
        elseif key=="alliance_help" then --军团协助
            -- local helplist=allianceHelpVoApi:getList(1)
            -- if helplist then
            --     count=SizeOfTable(helplist)
            -- end
        elseif key=="alliance_rebel_detail" then --叛军详情
            local rebellist=rebelVoApi:getRebelList(1)
            if rebellist then
                count=SizeOfTable(rebellist)
            end
        end
        if self == nil or self.bgLayer == nil then
            do return end
        end

        if self.redpointTb and self.redpointTb[key] then
            self.redpointTb[key]:setVisible(count > 0)
        end
    end
    if nameKey then
        refreshTip(nameKey)
    else
        if self.redpointTb then
            for k,v in pairs(self.redpointTb) do
                refreshTip(k)
            end
        end
    end
end

function allianceFunctionDialog2021:dispose()
    eventDispatcher:removeEventListener("allianceFunction.numChanged",self.listener)
    self.functionTb = nil
    self.cellHeight = nil
    self.redpointTb=nil
    self.listener=nil
    self.bgLayer = nil
    self=nil
end