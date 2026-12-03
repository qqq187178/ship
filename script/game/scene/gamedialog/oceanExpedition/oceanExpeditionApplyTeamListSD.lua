-- 远洋出征 申请列表小面板
oceanExpeditionApplyTeamListSD=smallDialog:new()
function oceanExpeditionApplyTeamListSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 750

    return nc
end

function oceanExpeditionApplyTeamListSD:init(layerNum,parent,memberList)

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
        if parent and parent.refreshTv then
            parent:refreshTv()
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("oceanExpedition_team_join_3"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-65-115))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-65))
    dialogBg:addChild(blackBg)

    local headStr = {getlocal("RankScene_name"),getlocal("RankScene_level"),getlocal("city_info_power")}
    local headPosX = {115,260,350,460}
    for k,v in pairs(headStr) do
        local headTitleLb = GetTTFLabelWrap(v,fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        headTitleLb:setAnchorPoint(ccp(0.5,1))
        headTitleLb:setPosition(headPosX[k],blackBg:getContentSize().height-10)
        headTitleLb:setColor(ccc3(140,221,255))
        blackBg:addChild(headTitleLb,2)
    end

    local cellWidth = self.dialogWidth 
    local cellHeight = 60
    local cellNum = SizeOfTable(memberList)

    local noNumLb = GetTTFLabelWrap(getlocal("oceanExpedition_team_prompt_2"),25,CCSizeMake(blackBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noNumLb:setAnchorPoint(ccp(0.5,0.5))
    noNumLb:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height/2)
    if cellNum>0 then
        noNumLb:setVisible(false)
    end
    blackBg:addChild(noNumLb,2)

    local listTv
    local function refreshListTv(list)
        if list then
            memberList = list
            cellNum = SizeOfTable(memberList)
        end
        if listTv then
            listTv:reloadData()
        end
        if noNumLb then
            if cellNum>0 then
                noNumLb:setVisible(false)
            else
                noNumLb:setVisible(true)
            end
        end
    end
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local memberVo = memberList[idx+1]
            if memberVo then

                local nameLb = GetTTFLabelWrap(memberVo[2],fontSize,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0.5,0.5))
                nameLb:setPosition(headPosX[1],cellHeight/2)
                cell:addChild(nameLb)

                local levelLb = GetTTFLabelWrap(memberVo[3],fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                levelLb:setAnchorPoint(ccp(0.5,0.5))
                levelLb:setPosition(headPosX[2],cellHeight/2)
                cell:addChild(levelLb)

                local forceLb = GetTTFLabelWrap(FormatNumber(tonumber(memberVo[4])),fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                forceLb:setAnchorPoint(ccp(0.5,0.5))
                forceLb:setPosition(headPosX[3],cellHeight/2)
                cell:addChild(forceLb)

                -- 查看部队
                local function lookHandler()
                    PlayEffect(audioCfg.mouseClick)
                    local function passCallBack(list)
                        refreshListTv(list)
                    end
                    oceanExpeditionVoApi:showMemberTroopDialog(self.layerNum+1,nil,memberVo[1],passCallBack,true)
                end
                local lookItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",lookHandler,nil,getlocal("alliance_list_check_info"),30)
                lookItem:setAnchorPoint(ccp(0.5,0.5))
                lookItem:setScale(0.55)
                lookItem:setPosition(headPosX[4],cellHeight/2)

                local btnMenu=CCMenu:createWithItem(lookItem)
                btnMenu:setTouchPriority(-(layerNum-1)*20-3)
                btnMenu:setPosition(ccp(0,0))
                cell:addChild(btnMenu,1)
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth,blackBg:getContentSize().height-10-40),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,120))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    blackBg:addChild(listTv)

    -- 全部拒绝
    local function allRefuseHandler()
        PlayEffect(audioCfg.mouseClick)
        if cellNum<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_team_apply_prompt"),28)
            do return end
        end
        local function okCallBack(list)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            refreshListTv(list)
        end
        oceanExpeditionVoApi:requestRefuseApplyTeamOneKey(okCallBack)
    end
    local allRefuseItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",allRefuseHandler,nil,getlocal("oceanExpedition_team_join_8"),25)
    allRefuseItem:setAnchorPoint(ccp(0.5,0.5))
    allRefuseItem:setScale(0.85)
    allRefuseItem:setPosition(ccp(self.dialogWidth/2-120,55))

    -- 全部批准
    local function allOkHandler()
        PlayEffect(audioCfg.mouseClick)
        if cellNum<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_team_apply_prompt"),28)
            do return end
        end
        local function okCallBack(list)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            refreshListTv(list)
        end
        oceanExpeditionVoApi:requestPassApplyTeamOneKey(okCallBack)
    end
    local allOkItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",allOkHandler,nil,getlocal("oceanExpedition_team_join_7"),25)
    allOkItem:setAnchorPoint(ccp(0.5,0.5))
    allOkItem:setScale(0.85)
    allOkItem:setPosition(ccp(self.dialogWidth/2+120,55))

    local btnMenu=CCMenu:createWithItem(allRefuseItem)
    btnMenu:addChild(allOkItem)
    btnMenu:setTouchPriority(-(layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu,1)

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

function oceanExpeditionApplyTeamListSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end




