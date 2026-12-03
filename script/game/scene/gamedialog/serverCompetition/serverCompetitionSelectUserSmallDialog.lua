-- 跨服大比拼 显示积分奖励小面板
serverCompetitionSelectUserSmallDialog=smallDialog:new()
function serverCompetitionSelectUserSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 550
    nc.dialogHeight = 700

    G_ap("public/allianceDomain/allianceDomainImage2")

    return nc
end

function serverCompetitionSelectUserSmallDialog:init(layerNum)

    self.layerNum=layerNum
    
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

    local titleLb=GetTTFLabel(getlocal("shanBattleReward_tab1"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-20,self.dialogHeight-70))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-55))
    dialogBg:addChild(blackBg)

    local bgWidth = blackBg:getContentSize().width
    local bgHeight = blackBg:getContentSize().height
    local labelPosX = {50,150,265,350,450}
    local layerTb = {}
    for k=1,2 do
        local layerBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        layerBg:setContentSize(CCSize(bgWidth,bgHeight-10-45-40-55))
        layerBg:setAnchorPoint(ccp(0,0))
        layerBg:setOpacity(0)
        if k==1 then
            layerBg:setPosition(0,0)
            layerBg:setVisible(true)
        else
            layerBg:setPosition(-9999,-9999)
            layerBg:setVisible(false)
        end
        blackBg:addChild(layerBg)

        table.insert(layerTb,layerBg)

        local cellWidth,cellHeight = bgWidth,80
        local list = k==1 and serverCompetitionVoApi:getGiveListForFriend() or serverCompetitionVoApi:getGiveListForAlliance()
        local cellNum = SizeOfTable(list)
        local listTv
        -- 显示奖励
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local indexLb = GetTTFLabelWrap(idx+1,G_t5,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                indexLb:setPosition(labelPosX[1],cellHeight/2)
                cell:addChild(indexLb) 

                local cellData = list[idx+1]

                local nameLb = GetTTFLabelWrap(cellData.nickname,G_t5,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                nameLb:setPosition(labelPosX[2],cellHeight/2)
                cell:addChild(nameLb)

                local powerLb = GetTTFLabelWrap(FormatNumber(cellData.fc),G_t5,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                powerLb:setPosition(labelPosX[3],cellHeight/2)
                cell:addChild(powerLb) 

                local levelLb = GetTTFLabelWrap(cellData.lv,G_t5,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                levelLb:setPosition(labelPosX[4],cellHeight/2)
                cell:addChild(levelLb)

                local function sendHandler()
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function suerHandler()
                            local function RequestCallBack()
                                self:close()
                            end
                            serverCompetitionVoApi:recivePersonRankReward(RequestCallBack,tonumber(cellData.uid))
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),suerHandler,getlocal("dialog_title_prompt"),getlocal("serverCompetition_reward_send_prompt",{cellData.nickname}),nil,layerNum+1)
                    end
                end
                local sendItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",sendHandler,nil,getlocal("alien_tech_send"),28)
                sendItem:setAnchorPoint(ccp(0.5,0.5))
                sendItem:setScale((cellHeight-20)/sendItem:getContentSize().height)
                sendItem:setPosition(labelPosX[5],cellHeight/2)
                sendItem:setScale(0.7)

                local sendMenu = CCMenu:createWithItem(sendItem)
                sendMenu:setTouchPriority(-(layerNum-1)*20-3)
                sendMenu:setPosition(0,0)
                cell:addChild(sendMenu)

                local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
                lineSp:setScaleX((cellWidth-10)/lineSp:getContentSize().width)
                lineSp:setAnchorPoint(ccp(0.5,0))
                lineSp:setPosition(cellWidth/2,0)
                cell:addChild(lineSp)

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(bgWidth,layerBg:getContentSize().height),nil)
        listTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(0,60)
        listTv:setMaxDisToBottomOrTop(80)
        layerBg:addChild(listTv)
    end

    local tabTb = {}
    local function tabClick(tag)
        -- if G_checkClickEnable()==false then
        --     do return end
        -- else
        --     base.setWaitTime=G_getCurDeviceMillTime()
        -- end
        PlayEffect(audioCfg.mouseClick)
        for k,v in pairs(tabTb) do
            local tabBtnLabel=tolua.cast(v:getChildByTag(11),"CCLabelTTF")
            if v:getTag()==tag then
                v:setEnabled(false)
                layerTb[k]:setPosition(0,0)
                layerTb[k]:setVisible(true)
                if tabBtnLabel then
                    tabBtnLabel:setColor(ccc3(183,247,255))
                end
            else
                v:setEnabled(true)
                layerTb[k]:setPosition(-9999,-9999)
                layerTb[k]:setVisible(false)
                if tabBtnLabel then
                    tabBtnLabel:setColor(ccc3(112,148,163))
                end
            end
        end
    end

    local tabItem1 = GetButtonItem4("newBigTabBtn.jpg","newBigTabBtn_donw.jpg",nil,tabClick)
    tabItem1:setAnchorPoint(ccp(0.5,1))
    tabItem1:setPosition(bgWidth/4,bgHeight+1)
    local itemScale = (bgWidth/2)/tabItem1:getContentSize().width
    tabItem1:setScaleX(itemScale)
    tabItem1:setEnabled(false)
    local titleLb=GetTTFLabelWrap(getlocal("friend_title"),G_t5,CCSizeMake(tabItem1:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setTag(11)
    titleLb:setPosition(ccp(tabItem1:getContentSize().width/2,tabItem1:getContentSize().height/2))
    titleLb:setColor(ccc3(183,247,255))
    titleLb:setScaleX(1/itemScale)
    tabItem1:addChild(titleLb,6)

    local tabItem2 = GetButtonItem4("newBigTabBtn.jpg","newBigTabBtn_donw.jpg",nil,tabClick)
    tabItem2:setAnchorPoint(ccp(0.5,1))
    tabItem2:setPosition(bgWidth*3/4,bgHeight+1)
    tabItem2:setScaleX(itemScale)

    titleLb=GetTTFLabelWrap(getlocal("alliance_list_scene_name"),G_t5,CCSizeMake(tabItem2:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setTag(11)
    titleLb:setPosition(ccp(tabItem2:getContentSize().width/2,tabItem2:getContentSize().height/2))
    titleLb:setScaleX(1/itemScale)
    tabItem2:addChild(titleLb,6)

    local tabMenu = CCMenu:create()
    tabMenu:addChild(tabItem1)
    tabMenu:addChild(tabItem2)
    tabMenu:setTouchPriority(-(layerNum-1)*20-5)
    tabMenu:setPosition(0,0)
    blackBg:addChild(tabMenu)

    tabItem1:setTag(1)
    tabItem2:setTag(2)
    table.insert(tabTb,tabItem1)
    table.insert(tabTb,tabItem2)

    local headStr = {getlocal("allianceDomain_war_mem_idx"),getlocal("RankScene_name"),getlocal("showAttackRank"),getlocal("RankScene_level"),getlocal("alliance_list_scene_operator")}
    for k,v in pairs(headStr) do
        local titleLb=GetTTFLabelWrap(v,G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setPosition(labelPosX[k],bgHeight-tabItem2:getContentSize().height-23)
        blackBg:addChild(titleLb)
    end

    local config = serverCompetitionVoApi:getConfig()
    local selectDescLb = GetTTFLabelWrap(getlocal("serverCompetition_send_select_desc",{config.givenScore}),G_t5,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    selectDescLb:setAnchorPoint(ccp(0.5,0.5))
    selectDescLb:setPosition(bgWidth/2,25)
    blackBg:addChild(selectDescLb)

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

function serverCompetitionSelectUserSmallDialog:dispose()
    self.dialogWidth = 500
    self.dialogHeight = 300
    self = nil
    G_rp("public/allianceDomain/allianceDomainImage2")

end




