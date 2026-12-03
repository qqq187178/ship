-- 五星同盟排行榜详情面板
acWxtmRankDetailDialog=smallDialog:new()

function acWxtmRankDetailDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectedTabIndex = 1
    nc.layerNum = nil -- 层级
    nc.bgSize = nil

    return nc
end

function acWxtmRankDetailDialog:showDialog(layerNum, rankData, rankIndex, rankType)
    local function callFun()
        local td=acWxtmRankDetailDialog:new()
        local dialog=td:init(layerNum, rankData, rankIndex, rankType)
        sceneGame:addChild(dialog, layerNum)
    end
    callFun()
end


--layerNum:层次
function acWxtmRankDetailDialog:init(layerNum, rankData, rankIndex, rankType)

    local vo=acWxtmVoApi:getAcVo()
    self.layerNum = layerNum
    self.bgSize = CCSizeMake(600,800)
    self.rankData = rankData
    self.rankIndex = rankIndex
    self.rankType = rankType
    self.showRankData = {}
    
    self:getRealRankData()
    self.dialogLayer=CCLayer:create()

    -- 点击阴影区域关闭面板
    local function touchBackSpFunc()

    end
    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchBackSpFunc)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setIsSallow(true)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.dialogLayer:addChild(touchDialogBg,1)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(303, 65, 2, 10),function()end)
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    dialogBg:setIsSallow(true)
    dialogBg:setContentSize(self.bgSize)
    dialogBg:setAnchorPoint(ccp(0.5,0.5))    
    dialogBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.bgLayer = dialogBg
    self.dialogLayer:addChild(self.bgLayer,2)


    local titleLb=GetTTFLabel(getlocal("ac_wxtm_lb20"),G_t9)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width*0.5,self.bgSize.height-25))
    self.bgLayer:addChild(titleLb)

    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png", exitCallback, 6, "", 22, 7)
    exitBtn:setAnchorPoint(ccp(0.5, 0.5))
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    exitMenu:setPosition(ccp(self.bgSize.width - 40, self.bgSize.height - 25))
    self.bgLayer:addChild(exitMenu)


    -- 排行榜构造更改
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_wxtm_ranksma_top_bg.png", CCRect(4, 16, 2, 2),function()end)
    topBg:setTouchPriority(-(layerNum-1)*20-1)
    topBg:setContentSize(CCSizeMake(580,40))
    topBg:setAnchorPoint(ccp(0.5,1))    
    self.bgLayer:addChild(topBg)
    topBg:setPosition(ccp(self.bgSize.width /2,self.bgSize.height - 50))
    -- 添加四个文本
    G_addWrapLb(topBg, ccp(50, topBg:getContentSize().height / 2), getlocal("ac_wxtm_rank"), G_getLS(22, 18), 120, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2, fColor=ccc3(205, 253, 255)})
    G_addWrapLb(topBg, ccp(160, topBg:getContentSize().height / 2), getlocal("ac_wxtm_alliance"), G_getLS(22, 18), 120, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2, fColor=ccc3(205, 253, 255)})
    local attstr  = "ac_wxtm_attack"
    if  self.rankType == 2 then
        attstr  = "ac_wxtm_addhp"
    end
    G_addWrapLb(topBg, ccp(310, topBg:getContentSize().height / 2), getlocal(attstr), G_getLS(22, 18), 120, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2, fColor=ccc3(205, 253, 255)})
    G_addWrapLb(topBg, ccp(470, topBg:getContentSize().height / 2), getlocal("ac_wxtm_serve"), G_getLS(22, 18), 120, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2, fColor=ccc3(205, 253, 255)})



    local btnW1=174
    local midW1=15
    local fontSize = G_getLS(20,18)
    local sx=G_getCenterSx(G_getW(self.bgLayer), btnW1, 3, midW1)
    self.hasNoDataLb = G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2, G_getH(self.bgLayer)/2), getlocal("serverWarLocal_noData"), fontSize, 400, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
    self.hasNoDataLb:setVisible(false)
    self.cellHeight = 90
    self.cellWidth = self.bgSize.width - 20

    if #self.showRankData > 0 then
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgSize.width - 20, self.bgSize.height - 70 - 25 - 30), nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
        self.tv:setAnchorPoint(ccp(0, 0))
        self.tv:setPosition(ccp(10, 25))
        self.tv:setMaxDisToBottomOrTop(120)
        self.bgLayer:addChild(self.tv)
    else
        self.hasNoDataLb:setVisible(true)
    end

    return self.dialogLayer
end

function acWxtmRankDetailDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return #self.showRankData
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local fontSize = G_getLS(20,18)
        local function cellClick1()
        end
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_wxtm_taskCellBg.png", CCRect(13, 13, 2, 2), cellClick1)
        backSprie:setContentSize(CCSizeMake(self.cellWidth, self.cellHeight - 5))
        backSprie:setAnchorPoint(ccp(0, 1))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie)
        backSprie:setPosition(ccp(0, self.cellHeight))
        if idx < 3 then
            local str = "ac_wxtm_titleBg"..(idx +1)..".png"
            G_addSp(backSprie, ccp(0, backSprie:getContentSize().height), str, {anchorCcp=ccp(0, 1)})
        end



        
        local centerX,centerY=backSprie:getContentSize().width/2,backSprie:getContentSize().height/2
        local rankData
        
        local rankStr="" -- 排名
        local nameStr="" -- 军团名
        local valueStr="" -- 贡献值
        local serverNameStr="" -- 服务器名

        rankData=self.showRankData[idx + 1]
        if rankData~=nil then
            rankStr = self.rankCfg.rank[1] + idx
            valueStr=rankData[2] or 0
            if rankData[3] then
                nameStr=rankData[3]
            end
            if rankData[4] then
                serverNameStr=rankData[4]
            end
        end

        local lbWidth = (G_getW(backSprie) - 20)/4
        local sx = 60

        -- 排名
        if idx < 3 then
            local iconstr = "ac_wxtm_rank_icon"..(idx + 1)..".png"
            local rannkicon = G_addSp(backSprie, ccp(70, backSprie:getContentSize().height/ 2), iconstr, {anchorCcp=ccp(0.5, 0.5)})
        else
            local rannkicon = G_addSp(backSprie, ccp(70, backSprie:getContentSize().height/ 2), "ac_wxtm_rank_icon4.png", {anchorCcp=ccp(0.5, 0.5)})
            G_addWrapLb(backSprie, ccp(70, centerY), rankStr, fontSize, lbWidth, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2})
        end
        -- 军团名字
        G_addWrapLb(backSprie, ccp(sx + lbWidth,centerY), nameStr, fontSize, lbWidth, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=2})

        local valueLabelzStr = FormatNumber(valueStr)
        if self.rankType == 2 then
            valueLabelzStr = FormatNumber(valueStr)
        end

        -- 伤害/回复值
        G_addWrapLb(backSprie, ccp(sx + lbWidth*2, centerY), valueLabelzStr, fontSize, lbWidth, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=2})

        -- 服务器名
        G_addWrapLb(backSprie, ccp(sx + lbWidth*3, centerY), serverNameStr, fontSize, lbWidth, {anchorCcp=ccp(0.5,0.5), lbType="center",childNum=2})
    
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acWxtmRankDetailDialog:getRealRankData()
    local vo = acWxtmVoApi:getAcVo()
    local rankCfg
    if self.rankType == 1 then
        rankCfg = vo.acCfg.killRankList[self.rankIndex]
    elseif self.rankType == 2 then
        rankCfg = vo.acCfg.recoverRankList[self.rankIndex]
    end

    local beginIndex = rankCfg.rank[1]
    local endIndex = rankCfg.rank[2]
    self.rankCfg = rankCfg
    
    for k,v in pairs(self.rankData) do
        if k >= beginIndex and k <= endIndex and v then
            table.insert(self.showRankData, v)
        end
    end

end
function acWxtmRankDetailDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.rankData = nil
    self.rankIndex = nil
    self.rankType = nil
    self.showRankData = nil
    self.rankCfg = nil
    self.bgSize = nil
    self.layerNum = nil
    self = nil
end