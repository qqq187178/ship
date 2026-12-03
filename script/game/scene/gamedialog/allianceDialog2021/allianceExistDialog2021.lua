allianceExistDialog2021=commonDialog:new()

function allianceExistDialog2021:new(layerNum,searchName)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.layerNum=layerNum
    nc.searchName=searchName
    nc.redpointTb={}

    G_ap("public/newAllianceImage2021/newAllianceImage2021")
    G_ap("boatImage/pressedPkg/newUI_image/newAllianceImage") -- newAlliance_icon.png
    G_ap("public/allianceActiveImage")
    G_ap("public/bestMixer/bestMixerImage")
    G_ap("public/defenceEnemy/defenceEnemyImage")

    return nc
end

function allianceExistDialog2021:initBg()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
end

function allianceExistDialog2021:doUserHandler()
    self:initNewTabLayer1()
    self:initBottomBtns()
    G_WeakTb.allianceDialog=self

    local function refreshListener(event,data)
        self:initAllianceFunctions()
        self:refreshUI()
    end
    -- 和军团角色相关的功能按钮在角色信息发生变动时加个刷新
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("alliance.memberInfo.change",refreshListener)
end

function allianceExistDialog2021:initNewTabLayer1()
    local width=self.bgLayer:getContentSize().width
    local height=self.bgLayer:getContentSize().height
    local alliance=allianceVoApi:getSelfAlliance()
    local topHeight = 90

    -- 军团基本信息
    local headBg = G_addSp_noPlist(self.bgLayer, "public/newAllianceImage2021/allianceImage2021_headBg.jpg", ccp(G_SW*0.5, G_SH-topHeight), {anchorCcp=ccp(0.5,1)})

    -- 旗帜
    local flagX = 177
    local flagY = G_getH(headBg) - 65
    local flagHeight = 0
    local function showCreateFlagFunc()
        if base.allianceFlagSwitch~=1 then
            do return end
        end
        if allianceVoApi:getSelfAlliance() and allianceVoApi:getSelfAlliance().role and tonumber(allianceVoApi:getSelfAlliance().role)<1 then 
            do return end
        end
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        allianceFlagVoApi:showSelectAllianceFlagDialog(self.layerNum+1)
    end
    local icon = LuaCCSprite:createWithSpriteFrameName("newAlliance_icon.png",showCreateFlagFunc)
    icon:setAnchorPoint(ccp(0.5, 1))
    icon:setPosition(flagX,flagY)
    icon:setTouchPriority(-(self.layerNum-1)*20-4)
    headBg:addChild(icon)
    flagHeight = G_getH(icon)

    -- 军团旗帜
    if base.allianceFlagSwitch==1 then
        -- 隐藏默认
        icon:setOpacity(0)

        if alliance.allianceFlag and SizeOfTable(alliance.allianceFlag)==SizeOfTable(allianceFlagCfg.list) then
        else
            local flagType = allianceFlagVoApi:getDefaultFlag(alliance.name)
            allianceFlagVoApi:setFlagType(flagType)
            allianceFlagVoApi:setTmpFlagType(flagType)
        end
        local allianceSp,allianceIcon = allianceFlagVoApi:getCurFlagAndIcon(nil,nil,true)
        if allianceSp and allianceIcon then
            allianceSp:setScale(icon:getContentSize().height/allianceSp:getContentSize().height)
            allianceSp:setAnchorPoint(ccp(0.5, 1))
            allianceSp:setPosition(flagX, flagY)

            allianceIcon:setAnchorPoint(ccp(0.5,0.5))
            allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
            allianceSp:addChild(allianceIcon,1)

            local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
            pole:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height+12)
            pole:setAnchorPoint(ccp(0.5,1))
            allianceSp:addChild(pole,-1)

            headBg:addChild(allianceSp,2)

            local bgParticle = CCParticleSystemQuad:create("public/allianceFlag/allianceFlagLight_1.plist")
            bgParticle:setPositionType(kCCPositionTypeGrouped)
            bgParticle:setPosition(ccp(allianceSp:getPositionX(),allianceSp:getPositionY()-allianceSp:getContentSize().height/2))
            bgParticle:setAutoRemoveOnFinish(true)
            headBg:addChild(bgParticle,1)
            bgParticle:resetSystem()

            allianceFlagVoApi:setUIObjAtAllianceInfo(allianceSp,allianceIcon)

            if allianceVoApi:getSelfAlliance() and allianceVoApi:getSelfAlliance().role and tonumber(allianceVoApi:getSelfAlliance().role)>0 then
                local editLb = GetTTFLabelWrap(getlocal("alliance_flag_edit_prompt"),18,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
                editLb:setAnchorPoint(ccp(0.5,1))
                editLb:setPosition(ccp(allianceSp:getPositionX(),allianceSp:getPositionY()-30))
                editLb:setOpacity(0)
                headBg:addChild(editLb,3)

                local delayTime1 = CCDelayTime:create(1.5)
                local showIn1 = CCFadeIn:create(0.5)
                local delayTime2 = CCDelayTime:create(0.3)
                local showOut1 = CCFadeOut:create(0.5)
                local showIn2 = CCFadeIn:create(0.5)
                local delayTime3 = CCDelayTime:create(0.3)
                local showOut2 = CCFadeOut:create(0.5)
                local delayTime4 = CCDelayTime:create(1.5)
                local acArr = CCArray:create()
                acArr:addObject(delayTime1)
                acArr:addObject(showIn1)
                acArr:addObject(delayTime2)
                acArr:addObject(showOut1)
                acArr:addObject(showIn2)
                acArr:addObject(delayTime3)
                acArr:addObject(showOut2)
                acArr:addObject(delayTime4)
                local seq=CCSequence:create(acArr)
                editLb:runAction(CCRepeatForever:create(seq))
            end
        end
    end

    -- 军团等级
    self.myAllianceLv = GetTTFLabel(G_LV()..alliance.level, 24)
    self.myAllianceLv:setAnchorPoint(ccp(0.5, 1))
    self.myAllianceLv:setPosition(flagX, flagY - flagHeight + 5)
    headBg:addChild(self.myAllianceLv)

    -- 军团名字
    local allianceNameWidth = G_getW(headBg)/2 - 20
    self.myAllianceName = GetTTFLabelWrap(alliance.name,24,CCSizeMake(allianceNameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.myAllianceName:setAnchorPoint(ccp(0.5, 1))
    self.myAllianceName:setPosition(G_getW(headBg)/2, headBg:getContentSize().height - 15)
    self.myAllianceName:setColor(G_ColorWhite)
    headBg:addChild(self.myAllianceName)

    -- 军团改名
    local function changeName( ... )
        if G_checkClickEnable()==false then
            do
            return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/mergerServersChangeNameDialog"
        mergerServersChangeNameDialog:create(self.layerNum+1,getlocal("alliance_changeName"),getlocal("alliance_changeContent",{getlocal("alliance_list_scene_name"),getlocal("alliance_list_scene_name"),getlocal("alliance_list_scene_name")}),2)
    end
    if alliance and alliance.name and string.find(alliance.name,"@")~=nil then
        self.changeNameItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",changeName,nil,getlocal("changename"),28)
        self.changeNameItem:setScale(0.6)
        self.changeNameItem:setAnchorPoint(ccp(1,1))
        local changeNameMenu=CCMenu:createWithItem(self.changeNameItem);
        changeNameMenu:setPosition(ccp(headBg:getContentSize().width-10,headBg:getContentSize().height-10))
        changeNameMenu:setTouchPriority(-(self.layerNum-1)*20-4);
        headBg:addChild(changeNameMenu)
    end


    local iconX = G_getW(headBg)/2 -- 图标位置
    local lbX = iconX + 60 -- 文本位置
    local lbWidth = G_getW(headBg) - lbX - 10 -- 文字宽度
    local numAddPos = 30 -- 图标和文字之间的间隔 
    local lineInterval = 40 -- 每一行之间的间隔
    local posY = flagY
    

    -- 团长
    local leaderIconSp = G_addSp(headBg, ccp(iconX, posY), "allianceImage2021_leaderIcon.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    self.myAllianceLeader = GetTTFLabel(G_getShowNameForGm(alliance.leaderId,alliance.leaderName),G_t11)
    self.myAllianceLeader:setAnchorPoint(ccp(0, 0.5))
    self.myAllianceLeader:setPosition(lbX, posY)
    headBg:addChild(self.myAllianceLeader)
    posY = posY - lineInterval

    -- 战斗力
    local myAllianceAttackSp = G_addSp(headBg, ccp(iconX, posY), "allianceImage2021_powerIcon.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    self.myAllianceAttack = GetTTFLabel(FormatNumber(alliance.fight), G_t11)
    self.myAllianceAttack:setAnchorPoint(ccp(0, 0.5))
    self.myAllianceAttack:setPosition(lbX, posY)
    headBg:addChild(self.myAllianceAttack)
    posY = posY - lineInterval

    -- 军团人数
    local myAllianceNumSp = G_addSp(headBg, ccp(iconX, posY), "allianceImage2021_membersIcon.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    local memberNum=0
    local memberTab=allianceMemberVoApi:getMemberTab()
    if memberTab then
        memberNum=SizeOfTable(memberTab)
    end
    local amaxnum=playerCfg["allianceMember"][alliance.level]
    self.myAllianceNum = GetTTFLabel(getlocal("scheduleChapter",{memberNum,amaxnum}), G_t11)
    self.myAllianceNum:setAnchorPoint(ccp(0, 0.5))
    self.myAllianceNum:setPosition(lbX, posY)
    headBg:addChild(self.myAllianceNum)
    posY = posY - lineInterval

    -- 军团资金
    local myAlliancePointSp = G_addSp(headBg, ccp(iconX, posY), "allianceImage2021_moneyIcon.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    self.myAlliancePoint = GetTTFLabel(FormatNumber(alliance.point),G_t11)
    self.myAlliancePoint:setAnchorPoint(ccp(0, 0.5))
    self.myAlliancePoint:setPosition(lbX, posY)
    headBg:addChild(self.myAlliancePoint)
    posY = posY - lineInterval

    -- 军团排名
    -- local myAllianceRankSp = G_addSp(headBg, ccp(iconX, posY), "allianceImage2021_moneyIcon.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    -- self.myAllianceRank = GetTTFLabel(FormatNumber(alliance.rank),G_t11)
    -- self.myAllianceRank:setAnchorPoint(ccp(0, 0.5))
    -- self.myAllianceRank:setPosition(lbX, posY)
    -- headBg:addChild(self.myAllianceRank)
    -- posY = posY - lineInterval

    -- 礼物等级
    local giftOpenFlag = allianceGiftVoApi:checkOpen()
    if giftOpenFlag == true then
        local giftLv = allianceGiftVoApi:getGiftLv()
        local myAllianceGiftSp = G_addSp(headBg, ccp(iconX, posY), "allianceImage2021_giftIcon.png", {anchorCcp=ccp(0, 0.5), childNum=1})
        self.myAllianceGift = GetTTFLabel(G_LV()..giftLv,G_t11)
        self.myAllianceGift:setAnchorPoint(ccp(0, 0.5))
        self.myAllianceGift:setPosition(lbX, posY)
        headBg:addChild(self.myAllianceGift)
    end


    -- 公告区
    local noticeTitleLine = G_addSp(headBg, ccp(G_getW(headBg)/2, G_getH(headBg)-325), "allianceImage2021_noticeLine.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local noticeTitleLb = G_addLb(noticeTitleLine, getCenterPoint(noticeTitleLine), getlocal("alliance_noticeNew"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=G_ColorWhite})

    -- 编辑按钮
    local function settingHandler()
        PlayEffect(audioCfg.mouseClick)
        local function saveCallback(aid,internalNotice,foreignNotice,joinNeedLv,joinNeedFc,joinType)
            local valueTab={aid=aid,type=joinType,level_limit=joinNeedLv,fight_limit=joinNeedFc,notice=internalNotice,desc=foreignNotice}
            allianceVoApi:setSelfAlliance(valueTab)
        end
        allianceSmallDialog:allianceSettingsDialog("PanelHeaderPopup.png",CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,4,saveCallback,alliance)
    end

    if self.settingsBtn==nil then
        local item = GetButtonItem("allianceImage2021_editIcon.png","allianceImage2021_editIcon.png","allianceImage2021_editIcon.png",settingHandler,1,"",20)
        item:setAnchorPoint(ccp(1, 0.5))
        self.settingsBtn = CCMenu:createWithItem(item)
        self.settingsBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        headBg:addChild(self.settingsBtn)
    end

    if self.settingsBtn then
        self.settingsBtnPosition = ccp(G_getW(headBg) - 10, noticeTitleLine:getPositionY())
        local roleStr = tostring(alliance.role)
        if roleStr=="2" or roleStr == "1" then
            self.settingsBtn:setPosition(self.settingsBtnPosition)
        else
            self.settingsBtn:setPosition(ccp(3000,0))
        end
    end

    -- 公告展示区
    local noticeBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 440), "allianceImage2021_noticeBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW - 30, G_is5x(150, 150)), {anchorCcp=ccp(0.5, 1), childNum = 2})
    local notice = alliance.notice
    self.notice = notice
    if notice == nil or string.len(notice) <= 0 then
        notice = getlocal("alliance_noteIfNil")
    end
    self.noticeValueLable=GetTTFLabelWrap(notice,22,CCSize(noticeBg:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.noticeValueLable:setAnchorPoint(ccp(0.5,1))
    self.noticeValueLable:setColor(G_subTitleColor)
    self.noticeValueLable:setPosition(ccp(noticeBg:getContentSize().width/2,noticeBg:getContentSize().height-50))
    noticeBg:addChild(self.noticeValueLable)

    -- 军团事件
    local eventKey="alliance_scene_event_title"
    local function allianceEventHandler()
        allianceVoApi:setUnReadEventNum(0)
        self:refreshNumTips(eventKey)
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceEventDialog"
        local td=allianceEventDialog:new(self.layerNum+1)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_scene_event_title"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local eventBg = G_addSp(self.bgLayer, ccp(G_SW/2, noticeBg:getPositionY() - G_getH(noticeBg) - 10), "allianceImage2021_eventBg.png", {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, touchNum=5, callFun=allianceEventHandler})
    self.allianceEventLb = G_addLb(eventBg, ccp(10, G_getH(eventBg)/2), getlocal("noEventDesc"), 20, {anchorCcp=ccp(0, 0.5), childNum=2, fColor=G_subTitleColor})

    -- 获取军团事件数据
    local function getEventsCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.alliance and sData.data.alliance.events then
                allianceEventVoApi:formatData(sData.data.alliance.events)
                self:refreshEventString()
            end
        end
    end
    local page=0
    socketHelper:allianceGetevents(page,getEventsCallback)

    -- 获取军团礼物数据
    if giftOpenFlag == true then
        local function realSwitchSubTab()
            if self:checkCanRefresh() == true then
                if self.myAllianceGift then
                    self.myAllianceGift:setString(G_LV()..allianceGiftVoApi:getGiftLv())
                end
            end
        end
        allianceGiftVoApi:initData(0, realSwitchSubTab)
    end

    -- 军团事件未读数量提示
    self.redpointTb[eventKey]=G_addSp(eventBg, ccp(G_getW(eventBg) - 20, G_getH(eventBg)-15), "newNumBg.png", {anchorCcp=ccp(1, 0)})
    self:refreshNumTips(eventKey)

    -- 军团功能数据
    self:initAllianceFunctions()
    -- 底下功能按钮的高度
    local botHeight = 130
    local tvHeight = eventBg:getPositionY() - G_getH(eventBg) - 10 - botHeight

    local function callBack(...)
        return self:eventHandlerNew(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tvNew=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvHeight),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tvNew:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tvNew:setPosition(ccp(0, botHeight + 5))
    self.tvNew:setMaxDisToBottomOrTop(0)
    self.bgLayer:addChild(self.tvNew, 1)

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

function allianceExistDialog2021:refreshEventString()
    if self.allianceEventLb ~= nil then
        if allianceEventVoApi:getEventNum()<=0 then
            self.allianceEventLb:setString(getlocal("noEventDesc"))
        else
            local allEvent=allianceEventVoApi:getAllEvent()
            if allEvent and allEvent[1] then
                local eventVo = allEvent[1]
                local message=eventVo.message
                local str = G_getPointStr(message, 510, 18)
                self.allianceEventLb:setString(str)
            end
        end
    end

end


function allianceExistDialog2021:refreshNumTips(nameKey)
    local function refreshTip(key)
        local count=0
        if key=="alliance_duplicate" then --军团副本
            local rewardCount,availableCount=allianceFubenVoApi:getFunbenRewards()
            count=availableCount
        elseif key=="alliance_scene_event_title" then --军团事件
            count=allianceVoApi:getUnReadEventNum()
        elseif key=="alliance_help" then --军团协助
            local helplist=allianceHelpVoApi:getList(1)
            if helplist then
                count=SizeOfTable(helplist)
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

-- 刷新界面
function allianceExistDialog2021:refreshUI()
    if self.tvNew then
        local recordPoint=self.tvNew:getRecordPoint()
        self.tvNew:reloadData()
        self.tvNew:recoverToRecordPoint(recordPoint)
    end
end

-- 军团功能部分 
function allianceExistDialog2021:eventHandlerNew(handler,fn,idx,cel)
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
        local fontSize = G_getLS(20, 14)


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

                -- 文字
                local qualityLb=GetTTFLabelWrap(getlocal(self.functionTb[funcIndex].nameKey),fontSize,CCSizeMake(iconWidth+30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                qualityLb:setAnchorPoint(ccp(0.5, 0.5))
                qualityLb:setPosition(ccp(iconX, lbY))
                qualityLb:setColor(lbColor)
                cell:addChild(qualityLb)

                -- 响应事件
                local function callFunc()
                    if self.tvNew:getScrollEnable()==true and self.tvNew:getIsScrolled()==false then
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
                local touchSp = G_addScale9Sp(cell, ccp(iconX, btnY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(iconWidth, iconWidth), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=callFunc, layerNum=self.layerNum, touchNum=3})
 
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
       
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        else
            return 1
        end
    end

end

-- 军团功能入口数据
function allianceExistDialog2021:initAllianceFunctions()  
    local function callBack2()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSkillDialog"
        local td=allianceSkillDialog:new(self.layerNum+1)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_technology"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end 
  
    local function callBack3()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceFuDialog"
        local td=allianceFuDialog:new(self.layerNum+1)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_duplicate"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end    
  
    local function callBack6()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceHelpDialog"
        local td = allianceHelpDialog:new(self.layerNum+1)
        local tbArr={getlocal("alliance_help_tab1"),getlocal("alliance_help_tab2"),getlocal("alliance_help_tab3")}
        local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0,0,400,350),CCRect(168,86,10,10),tbArr,nil,nil,getlocal("alliance_help"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
  
    local function callBack7()
        rebelVoApi:showMainDialog(self.layerNum+1)
    end

    local function showAllianceDomain()
        allianceDomainVoApi:showMainDialog(self.layerNum+1)
    end
  
    self.functionTb={
        -- 军团科技
        {icon="allianceImage2021_funIcon_tech.png",nameKey="alliance_technology",descKey="alliance_function_desc2",callBack=callBack2,index=3},
        -- 军团副本
        {icon="allianceImage2021_funIcon_duplicate.png",nameKey="alliance_duplicate",descKey="alliance_function_desc3",callBack=callBack3,index=4},
    }
    
    -- 军团海域
    if base.allianceDomainSwitch==1 then
        local hData={icon="allianceImage2021_funIcon_domain.png",nameKey="allianceDomain_main",descKey="allianceDomain_main_desc",callBack=showAllianceDomain,index=0}
        table.insert(self.functionTb,hData)
    end

    -- 军团活跃
    local function showAllianceActive()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceActiveDialog"
        local td=allianceActiveDialog:new(self)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{getlocal("world_scene_info"),getlocal("alliance_activie_reward")},nil,nil,getlocal("alliance_activie"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end 
    local allianceActive={icon="allianceImage2021_funIcon_active.png",nameKey="alliance_activie",descKey="allianceDomain_main_desc",callBack=showAllianceActive,index=1}
    table.insert(self.functionTb,allianceActive)

    -- 融合器
    if base.bestMixerSwitch == 1 or G_checkSwitchOpen("newBestMixer") then
        local function showBestMixer()
            if G_checkSwitchOpen("newBestMixer") then
                bestMixerNewVoApi:showEnterDialog(self.layerNum+1)
            elseif base.bestMixerSwitch == 1 then
                bestMixerVoApi:showEnterDialog(self.layerNum+1)
            end
        end
        local hData={icon="allianceImage2021_funIcon_mixer.png",iconbg="blueBg.png",nameKey="bestMixer_name",descKey="bestMixer_desc",callBack=showBestMixer,index=2}
        table.insert(self.functionTb,hData)
    end

    -- 军团科技
    if base.isAllianceSkillSwitch==0 then
        for k,v in pairs(self.functionTb) do
            if v.nameKey=="alliance_technology" then
                table.remove(self.functionTb,k)
            end
        end
    end

    -- 军团副本
    if base.isAllianceFubenSwitch==0 then
        for k,v in pairs(self.functionTb) do
            if v.nameKey=="alliance_duplicate" then
                table.remove(self.functionTb,k)
            end
        end
    end
  
    -- 军团帮助
    if base.allianceHelpSwitch==1 then
        local hData={icon="allianceImage2021_funIcon_help.png",nameKey="alliance_help",descKey="alliance_function_desc6",callBack=callBack6,index=5}
        table.insert(self.functionTb,hData)
    end

    -- 叛军来袭（抵抗叛军）
    if base.defenceEnemy == 1 then
        local function showDefenceEnemyDialog()
            -- 跨期清一下部队的数据
            local openTimes = defenceEnemyVoApi:getOpenTimes()
            if defenceEnemyVoApi:getHasOpenTimes() ~= openTimes then
                defenceEnemyVoApi:clear()
            end
  
            defenceEnemyVoApi:showDefenceEnemyMainDialog(self.layerNum+1)
        end
        local hData={icon="allianceImage2021_funIcon_defenceEnemy.png",iconbg="acDE_bg_enemyType_3.png",nameKey="rebelReactor_title",descKey="rebelReactor_desc",callBack=showDefenceEnemyDialog,index=7}
        table.insert(self.functionTb,hData)
    end
  
    -- 军团集结
    if base.armyGatherSwitch==1 then
        local function showAllianceGather()
            armyGatherVoApi:showListDialog(self.layerNum+1)
        end
        local hData={icon="allianceImage2021_funIcon_gather.png",nameKey="fireLand_aGather",descKey="fireLand_aGather_desc",callBack=showAllianceGather,index=8}
        table.insert(self.functionTb,hData)
    end

    -- 军团演习
    require("luascript/script/game/gamemodel/seaDrillWar/seaDrillWarVoApi")
    if seaDrillWarVoApi:switchOpen() then
        local function showSeaDrillWar()
            require("luascript/script/game/gamemodel/seaDrillWar/seaDrillWarVoApi")
            seaDrillWarVoApi:showMainDialog(self.layerNum+1)
        end
        local hData={icon="allianceImage2021_funIcon_seaDrillWar.png",nameKey="seaDrillWar_title",descKey="seaDrillWar_desc",callBack=showSeaDrillWar,index=8}
        table.insert(self.functionTb,hData)
    end

    local function sortList(a,b)
        if a.index<b.index then
            return true
        end
        return false
    end
    table.sort(self.functionTb,sortList)
end

function allianceExistDialog2021:initBottomBtns()
    local fontSize = G_getLS(20, 18)
    local fontColor = ccc3(179, 145, 122)
    local btnBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "allianceImage2021_botBtnBg.png", CCRect(112, 130, 1, 1), CCSizeMake(G_SW, 142), {anchorCcp=ccp(0.5, 0), childNum=2})

    local oneW = (self.bgLayer:getContentSize().width - 30)/4
    local btnY = 73
    local lbY = 10
    local startX = 15

    -- 军团成员
    local function memberClick(...)
        self:showAllianceMember(1)
    end

    local memberItem = GetButtonItem("allianceImage2021_membersEnter.png","allianceImage2021_membersEnter.png","allianceImage2021_membersEnter.png",memberClick,nil,nil,nil);
    memberItem:setAnchorPoint(CCPointMake(0.5,0.5))
    local memberBtn = CCMenu:createWithItem(memberItem)
    memberBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    memberBtn:setAnchorPoint(ccp(0.5,0.5))
    memberBtn:setPosition(ccp(startX+oneW/2, btnY))
    btnBg:addChild(memberBtn)

    local memberLb = GetTTFLabelWrap(getlocal("alliance_member"),fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    memberLb:setAnchorPoint(ccp(0.5,0))
    memberLb:setPosition(ccp(startX+oneW/2, lbY))
    memberLb:setColor(fontColor)
    btnBg:addChild(memberLb)

    -- 军团礼包
    local function giftClick()
        allianceGiftVoApi:showMainDialog(self.layerNum + 1)
    end
    local giftItem = GetButtonItem("allianceImage2021_giftEnter.png","allianceImage2021_giftEnter.png","allianceImage2021_giftEnter.png",giftClick,nil,nil,nil);
    giftItem:setAnchorPoint(CCPointMake(0.5,0.5))
    local giftBtn = CCMenu:createWithItem(giftItem)
    giftBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    giftBtn:setAnchorPoint(ccp(0.5,0.5))
    giftBtn:setPosition(ccp(startX+oneW + oneW/2, btnY))
    btnBg:addChild(giftBtn)

    -- 军团礼包红点提示
    local tipScale = 1
    local spStr = "allianceGift_redpoint.png"
    local giftTip = G_addSp(giftItem, ccp(G_getW(giftItem) - 20, G_getH(giftItem)-15), spStr, {anchorCcp=ccp(0, 0)})
    giftTip:setVisible(false)
    giftTip:setScale(tipScale)
    self.giftNumLb = G_addLb(giftTip, getCenterPoint(giftTip), "", 16/tipScale, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=G_ColorWhite})
    self.giftTip = giftTip

    local giftLb = GetTTFLabelWrap(getlocal("alliance_gift"),fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    giftLb:setAnchorPoint(ccp(0.5,0))
    giftLb:setPosition(ccp(startX+oneW + oneW/2,lbY))
    giftLb:setColor(fontColor)
    btnBg:addChild(giftLb)

    -- 军团商店
    local function shopClick()
        if base.ifAllianceShopOpen==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("building_not_open"),30)
            do return end
        end
        allianceShopVoApi:showShopDialog(self.layerNum+1)
    end
    local shopItem = GetButtonItem("allianceImage2021_shopEnter.png","allianceImage2021_shopEnter.png","allianceImage2021_shopEnter.png",shopClick,nil,nil,nil);
    shopItem:setAnchorPoint(CCPointMake(0.5,0.5))
    local shopBtn = CCMenu:createWithItem(shopItem)
    shopBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    shopBtn:setAnchorPoint(ccp(0.5,0.5))
    shopBtn:setPosition(ccp(startX+oneW/2 + oneW * 2, btnY))
    btnBg:addChild(shopBtn)

    local shopLb = GetTTFLabelWrap(getlocal("allianceShop"),fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    shopLb:setAnchorPoint(ccp(0.5,0))
    shopLb:setPosition(ccp(startX+oneW/2 + oneW * 2,lbY))
    shopLb:setColor(fontColor)
    btnBg:addChild(shopLb)

    -- 联盟功能
    local function functionClick(...)
        require "luascript/script/game/scene/gamedialog/allianceDialog2021/allianceFunctionDialog2021"
        local td=allianceFunctionDialog2021:new(self.layerNum+1,self)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_function"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local functionItem = GetButtonItem("allianceImage2021_funEnter.png","allianceImage2021_funEnter.png","allianceImage2021_funEnter.png",functionClick,nil,nil,nil);
    functionItem:setAnchorPoint(CCPointMake(0.5,0.5))
    local functionBtn = CCMenu:createWithItem(functionItem)
    functionBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    functionBtn:setAnchorPoint(ccp(0.5,0.5))
    functionBtn:setPosition(ccp(startX+oneW/2 + oneW * 3, btnY))
    btnBg:addChild(functionBtn)

    local functionLb = GetTTFLabelWrap(getlocal("alliance_function"),fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    functionLb:setAnchorPoint(ccp(0.5,0))
    functionLb:setPosition(ccp(startX+oneW/2 + oneW * 3, lbY))
    functionLb:setColor(fontColor)
    btnBg:addChild(functionLb)

    -- 联盟功能红点提示
    local funcTip = G_addSp(functionItem, ccp(G_getW(functionItem) - 18, G_getH(functionItem)-15), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5)})
    funcTip:setVisible(false)
    self.funcTip = funcTip

end

function allianceExistDialog2021:showAllianceMember(tabIndex)
    require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceDialogInfoTabNew"
    local td=allianceDialogInfoTabNew:new(tabIndex,self.layerNum+1,self)
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{getlocal("alliance_scene_member_list"),getlocal("alliance_donate"),getlocal("alliance_info_apply")},nil,nil,getlocal("alliance_member"),true,self.layerNum+1)
    sceneGame:addChild(dialog,self.layerNum+1)
end

function allianceExistDialog2021:tick()
    local alliance=allianceVoApi:getSelfAlliance()
    if alliance then
    
        if self.changeNameItem then

            if tostring(alliance.role)=="2" and string.find(alliance.name,"@")~=nil then
                self.changeNameItem:setEnabled(true)
                self.changeNameItem:setVisible(true)
            else
                self.changeNameItem:setEnabled(false)
                self.changeNameItem:setVisible(false)
            end
        end


        if self.settingsBtn then
            if tostring(alliance.role)=="2" then
                self.settingsBtn:setPosition(self.settingsBtnPosition)
            else
                if tostring(alliance.role)=="1" then
                    self.settingsBtn:setPosition(self.settingsBtnPosition.x-120,self.settingsBtnPosition.y)
                else
                    self.settingsBtn:setPosition(ccp(3000,80))
                end
            end
        end
        
        local notice = alliance.notice
        if self.notice ~= notice and self.noticeValueLable then
            self.notice = notice
            if notice == nil or string.len(notice) <= 0 then
                notice = getlocal("alliance_noteIfNil")
            end
            self.noticeValueLable:setString(notice)
        end

        if self.myAllianceLv then
            self.myAllianceLv:setString(G_LV()..alliance.level)
        end
        if self.myAllianceName then
            self.myAllianceName:setString(alliance.name)
        end
        if self.myAllianceLeader then
            self.myAllianceLeader:setString(G_getShowNameForGm(alliance.leaderId,alliance.leaderName))
        end
        if self.myAllianceAttack then
            self.myAllianceAttack:setString(FormatNumber(alliance.fight))
        end

        local memberNum=0
        local memberTab=allianceMemberVoApi:getMemberTab()
        if memberTab then
            memberNum=SizeOfTable(memberTab)
        end
        local amaxnum=playerCfg["allianceMember"][alliance.level]
        if self.myAllianceNum then
            self.myAllianceNum:setString(getlocal("scheduleChapter",{memberNum,amaxnum}))
        end
        if self.myAlliancePoint then
            self.myAlliancePoint:setString(FormatNumber(alliance.point))
        end
        if self.myAllianceRank then
            self.myAllianceRank:setString(FormatNumber(alliance.rank))
        end

        if self.myAllianceGift then
            local giftLv = allianceGiftVoApi:getGiftLv()
            self.myAllianceGift:setString(G_LV()..giftLv)
        end

        -- 军团礼包红点
        if self.giftTip then
            local giftNum = allianceGiftVoApi:getGiftRewardNum()
            local numStr = ""
            if giftNum > 0 then
                local len = string.len(giftNum)
                if len >= 3 then
                    numStr = "..."
                else
                    numStr = tostring(giftNum)
                end
            end
            self.giftTip:setVisible(giftNum > 0)
            self.giftNumLb:setString(numStr)
        end

        -- 军团功能红点
        if self.funcTip then
            local funcTb = {"alliance_rebel_detail"}
            local show = false
            for k, v in pairs(funcTb) do
                if v == "alliance_rebel_detail" then
                    local rebellist=rebelVoApi:getRebelList(1)
                    if rebellist and SizeOfTable(rebellist) > 0 then
                        show = true
                        do break end
                    end
                end
            end
            self.funcTip:setVisible(show)
        end
    end
end

function allianceExistDialog2021:dispose()
    G_rp("public/newAllianceImage2021/newAllianceImage2021")
    G_rp("boatImage/pressedPkg/newUI_image/newAllianceImage")
    G_rp("public/allianceActiveImage")
    G_rp("public/bestMixer/bestMixerImage")
    G_rp("public/defenceEnemy/defenceEnemyImage")
    G_rj("public/newAllianceImage2021/allianceImage2021_headBg.jpg")

    eventDispatcher:removeEventListener("alliance.memberInfo.change",self.refreshListener)
    self.refreshListener = nil

    allianceVoApi:setPage(1)
    self.giftTip = nil
    self.giftNumLb = nil
    self.funcTip = nil
    self.searchName = nil
    self=nil
    --清空全局公会板子表
    G_AllianceDialogTb=nil
    G_AllianceDialogTb={}
    if G_WeakTb.allianceDialog then
        G_WeakTb.allianceDialog=nil
    end
end