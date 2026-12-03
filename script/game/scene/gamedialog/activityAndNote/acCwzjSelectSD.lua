--[[
    选择界面
]]
acCwzjSelectSD=smallDialog:new()

function acCwzjSelectSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acCwzjSelectSD:init(layerNum, dialogSize, colorIdx, refreshCellFun)
    self.layerNum = layerNum
    local vo = acCwzjVoApi:getAcVo()
    local cfg = acCwzjVoApi:getAcCfg()
    self.colorIdx = colorIdx

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=dialogSize
    self.bgLayer:setContentSize(self.bgSize)
    
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    self.rewardTB = acCwzjVoApi:getColorCfg(colorIdx)
    self.cellHight = 160
    self.itemWidth = 130

    self.selectTb = {}
    self.selectNum = cfg.num[colorIdx]
    for i=1,self.selectNum do
        local itemCfg, lastNum = acCwzjVoApi:getSelectItem(colorIdx, i)
        if itemCfg then
            table.insert(self.selectTb, itemCfg.index)
        end
    end


    local titleLb = GetTTFLabelWrap(getlocal("pleaseChooseStr"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
    dialogBg:addChild(titleLb,2)

    local sy = titleLb:getPositionY() - G_getH(titleLb)/2 - 15
    local blackBgPosY = 100
    -- 底下的黑背景
    local blackBgHeight = sy - blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2), function()end)
    blackBg:setContentSize(CCSize(self.bgSize.width-4,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2,blackBgPosY)
    self.bgLayer:addChild(blackBg,1)

    -- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgSize.width-20, blackBgHeight - 5),nil)
    self.tv1:setPosition(ccp(10, blackBgPosY + 5))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(layerNum-1)*20-8)
    self.bgLayer:addChild(self.tv1,1)
    
    local function nilFunc()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtn:setPosition(self.bgSize.width - 30,self.bgSize.height - 23)
    dialogBg:addChild(closeBtn)

    --确定
    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function getReportLogCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                vo:updateSpecialData(sData.data.cwzj)
                if refreshCellFun then
                    refreshCellFun()
                end
                self:close()
            end
        end
        if #self.selectTb==self.selectNum then
            local function sortAsc(a,b)
                return a < b
            end
            table.sort(self.selectTb,sortAsc)
            socketHelper:cwzj_select(colorIdx, self.selectTb, getReportLogCallback)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_cwzj_tab1_select_limit_tips2"),30)
            self:close()
        end
        
    end

    local sureItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",sureHandler,2,getlocal("dailyAnswer_tab1_btn"),22)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.5, 55))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-9);
    dialogBg:addChild(sureMenu)
    
    local function nilFunc()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    topBg:setTouchPriority(-(layerNum-1)*20-8)
    local rect=CCSizeMake(640,320)
    topBg:setContentSize(rect)
    topBg:setOpacity(0)
    topBg:setAnchorPoint(ccp(0,0))
    topBg:setPosition(ccp(0,self.bgLayer:getContentSize().height))
    dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    bottomBg:setTouchPriority(-(self.layerNum-1)*20-8)
    local rect=CCSizeMake(640,320)
    bottomBg:setContentSize(rect)
    bottomBg:setOpacity(0)
    bottomBg:setAnchorPoint(ccp(0,0))
    bottomBg:setPosition(ccp(0,-200))
    dialogBg:addChild(bottomBg)

    self:show()

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function acCwzjSelectSD:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.rewardTB)/4)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acCwzjVoApi:getAcVo()
        local cfg = acCwzjVoApi:getAcCfg();

        local function showInfo(a, b, tag)
            local selectedIdx=self:isSelected(tag)
            if selectedIdx then -- 取消选中
                table.remove(self.selectTb, selectedIdx)
            else 
                if #self.selectTb>=self.selectNum then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_cwzj_tab1_select_limit_tips"),30)
                    return
                end
                table.insert(self.selectTb, tag)
            end
            local recordPoint = self.tv1:getRecordPoint()
            self.tv1:reloadData()
            self.tv1:recoverToRecordPoint(recordPoint)
        end

        local midW1=0
        local sx=G_getCenterSx(self.bgSize.width, self.itemWidth, 4, midW1)

        for i=1, 4 do
            local itemIndex = idx*4+i
            local rdCfg = self.rewardTB[itemIndex]
            if rdCfg then
                local reward = FormatItem(rdCfg.r)[1]
                local posX = sx + (i-1)*(self.itemWidth + midW1) - 10
                local posY = self.cellHight/2
                
                -- 奖励
                local function itemClick()
                --  propInfoDialog:create(sceneGame,reward,self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
                --  return false
                end

                local icon,iconScale = G_getItemIcon(reward,100,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-6)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(posX, posY)
                cell:addChild(icon, 1)

                local canSelect = true
                if rdCfg.lim then
                    local useNum = 0
                    local getList = vo.b and vo.b[self.colorIdx] or {}
                    for k,v in pairs(getList) do
                        if k=="i"..rdCfg.index then
                            useNum = v
                        end
                    end
                    local numLb = G_addLb(cell, ccp(posX, posY+50), (rdCfg.lim-useNum).."/"..rdCfg.lim, 20, {anchorCcp=ccp(0.5,0), childNum=1})
                    if useNum>=rdCfg.lim then
                        canSelect = false
                        numLb:setColor(G_ColorRed)
                    end
                end

                local numLabel = GetTTFLabel("x"..FormatNumber(reward.num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(G_getW(icon)-2, 5)
                icon:addChild(numLabel, 1)

                -- if reward.type == "p" then
                --     G_showPropDetail2(reward.key, icon, nil, nil, self.layerNum, nil, nil, nil, -(self.layerNum-1)*20-7)
                -- end

                local function addSelectSp()
                    -- 选择框
                    G_addScale9Sp(cell, ccp(posX, posY - 80), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(40, 40), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=showInfo, layerNum=self.layerNum, tag=rdCfg.index, touchNum=7} )
                    G_addSp(cell, ccp(posX, posY - 80), "ac_cwzj_sBkg.png", {anchorCcp=ccp(0.5, 0.5)})
                end

                if self:isSelected(rdCfg.index)~=nil then -- 选中的
                    addSelectSp()
                    G_addSp(cell, ccp(posX, posY - 80), "ac_cwzj_gou.png", {anchorCcp=ccp(0.5, 0.5)})
                elseif canSelect==false then
                else
                    addSelectSp()
                end
                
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

-- 是否被选中了
function acCwzjSelectSD:isSelected(sidx)
    local selectedIdx=nil
    for k,v in pairs(self.selectTb) do
        if v == sidx then
            selectedIdx = k
        end
    end
    return selectedIdx
end

function acCwzjSelectSD:dispose()
    self.layerNum = nil
    self.rewardTB= nil
    self.cellHight = nil
    self.itemWidth = nil
    self.bgSize = nil
    self.tv1 = nil
    self.selectNum = nil
    self.selectTb = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end