-- 珍品分配 选择成员
bestMixerSelectUserDialog=commonDialog:new()

function bestMixerSelectUserDialog:new(callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showData = {}
    nc.listTv = nil
    nc.tvNum = 0
    nc.closeCallBack = callBack

    G_ap("public/allianceDomain/allianceDomainImage2")

    return nc
end

function bestMixerSelectUserDialog:resetTab()
    
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-120))

end

--设置对话框里的tableView
function bestMixerSelectUserDialog:initTableView()

    local posXTb = {35,145,260,340,420}
    local widthTb = {70,150,80,80,80}
    local strTb = {getlocal("allianceDomain_war_mem_idx"),getlocal("alliance_scene_button_member"),getlocal("alliance_scene_member_duty"),getlocal("RankScene_level"),getlocal("city_info_power")}
    for k,v in pairs(strTb) do
        local strLb  = GetTTFLabelWrap(v,G_t4,CCSizeMake(widthTb[k],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        strLb:setAnchorPoint(ccp(0.5,0.5))
        strLb:setPosition(25+posXTb[k],G_VisibleSizeHeight-115)
        self.bgLayer:addChild(strLb,1)
    end

    local lineSp=LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
    lineSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,lineSp:getContentSize().height))
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-140)
    self.bgLayer:addChild(lineSp)

    self.tvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = 70
    self.showData = allianceMemberVoApi:getMemberTab()
    self.tvNum = SizeOfTable(self.showData)

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,G_VisibleSizeHeight-180),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.listTv:setPosition(ccp(25,35))
    self.bgLayer:addChild(self.listTv)
    self.listTv:setMaxDisToBottomOrTop(80)

    self.noNumLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"),25,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noNumLb:setAnchorPoint(ccp(0.5,0.5))
    self.noNumLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:addChild(self.noNumLb,1)
    if self.tvNum>0 then
        self.noNumLb:setVisible(false)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function bestMixerSelectUserDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.showData[idx+1]

        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
        backSprie:setContentSize(CCSizeMake(self.tvBgWidth,self.cellHeight))
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition(0,0)
        backSprie:setOpacity(0)
        cell:addChild(backSprie)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local posXTb = {35,145,260,340,420}
        local widthTb = {70,150,80,80,80}
        local strTb = {idx+1,cellData.name,getlocal("alliance_role"..cellData.role),cellData.level,FormatNumber(cellData.fight)}
        for k,v in pairs(strTb) do
            local strLb  = GetTTFLabelWrap(v,G_t11,CCSizeMake(widthTb[k],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            strLb:setAnchorPoint(ccp(0.5,0.5))
            strLb:setPosition(posXTb[k],bgHeight/2)
            if k==1 then
                strLb:setTag(12)
            end
            backSprie:addChild(strLb,1)
        end

        local function goToFunc()
            PlayEffect(audioCfg.mouseClick)
            if bestMixerVoApi:checkIsLockStatus()==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8469"),30)
                do return end
            end
            local function okHandler()
                self.closeCallBack(cellData.uid)
                self:close()
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("bestMixer_select_prompt",{cellData.name}),nil,self.layerNum+1)
        end
        local goToItem=GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",goToFunc,nil,getlocal("bestMixer_allot"),22)
        goToItem:setAnchorPoint(ccp(0.5,0.5))
        goToItem:setPosition(530,self.cellHeight/2)

        local goToMenu=CCMenu:createWithItem(goToItem)
        goToMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        goToMenu:setPosition(0,0)
        backSprie:addChild(goToMenu)

        local lineSp=LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
        lineSp:setContentSize(CCSizeMake(backSprie:getContentSize().width-10,lineSp:getContentSize().height))
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(backSprie:getContentSize().width/2,0)
        backSprie:addChild(lineSp)

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

-- function bestMixerSelectUserDialog:showCompleted()
--     G_hideAllCommonDialog(self)
-- end

function bestMixerSelectUserDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    

    -- G_displayAllCommonDialog()

    G_rp("public/allianceDomain/allianceDomainImage2")

end