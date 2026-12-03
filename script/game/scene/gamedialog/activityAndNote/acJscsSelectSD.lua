-- 金色传说 奖励选择的小弹板
acJscsSelectSD = smallDialog:new()
function acJscsSelectSD:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 530
    nc.thisH = 530
    nc.tag = nil -- 复选框的选中状态

    return nc
end

function acJscsSelectSD:init(layerNum, parent, btnStr, callBack)
    
    self.layerNum = layerNum
    self.parent = parent
    self.callBack = callBack
    self.btnStr = btnStr

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local titleStr=getlocal("ac_jscs_lb16")
    local titleLb = GetTTFLabel(titleStr, 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("ac_common_close.png", "ac_common_close_down.png", "ac_common_close_down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.thisW - 3, self.thisH+2)


    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:addChild(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function acJscsSelectSD:initTableView()
    local fontSize = G_getLS(20, 16)
    -- 一行描述
    local descStr = getlocal("ac_jscs_lb17")
    if acJscsVoApi:getTimes() >= 1 then
        descStr = getlocal("ac_jscs_lb21")
    end
    local topLb = G_addWrapLb(self.bgLayer, ccp(10, self.thisH - 55), descStr, fontSize, self.thisW - 20, {anchorCcp=ccp(0, 1), lbType="left", fColor=G_ColorBlue})

    -- 黑色的背景
    local botHeight = 110
    local blackHeight = topLb:getPositionY() - botHeight - G_getH(topLb) - 5
    local blackBg = G_addScale9Sp(self.bgLayer, ccp(self.thisW/2, botHeight), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.thisW - 6, blackHeight), {anchorCcp=ccp(0.5, 0), opacity=180})
    local state = acJscsVoApi:checkCanChooseAndGetReward() -- 奖励领取状态

    -- 按钮
    local function btnClick()
        PlayEffect(audioCfg.mouseClick)
        -- 首次领取先让选类型
        if acJscsVoApi:checkCanChooseAndGetReward() == 1 and self.tag == nil and acJscsVoApi:getTimes() < 1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jscs_lb13"),30)
            do return end
        end
        if self.callBack then
            self.callBack(self.tag)
        end
        self:close()
    end
    local confirmBtn, btnMenu=G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW/2, 25), self.btnStr, "ac_common_btn15.png", "ac_common_btn16.png", btnClick, {anchorCcp=ccp(0.5, 0), lbTag=1000, touchNum=4})

    -- 一行描述
    local descLb = G_addWrapLb(self.bgLayer, ccp(btnMenu:getPositionX(), btnMenu:getPositionY() + G_getH(confirmBtn) + 5), getlocal("ac_jscs_lb8"), fontSize, G_getW(blackBg) - 20, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=G_ColorBlue})
    if acJscsVoApi:getTimes() >= 1 then
        descLb:setVisible(false)
    end

    -- tv
    local tvPosY = 5
    self.tvH = blackHeight - 35
    local tvLen = 1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tvW = G_getW(blackBg) - 20
    self.tv = G_addTv(blackBg, ccp(10, 0), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, tvLen)

end

function acJscsSelectSD:tvHandler(cell,idx,cellH)
    local vo = acJscsVoApi:getAcVo()
    local fontSize = G_getLS(20, 16)

    if acJscsVoApi:getTimes() < 1 then -- 没领过军装
        if vo and vo.acCfg then
            --（1=战列舰套装，2=潜艇套装，3=护卫舰套装，4=航母套装）
            local showNum = #vo.acCfg.boxChoice
            local beginX = 55
            local itemW = 186
            local singleItemWidth = 220
            local singleItemHeight = 145
            local beginY = self.tvH
    
            local iconWidth = 58 
            local midWidth = 10
    
            for i = 1, showNum do
                -- 背景图
                local indexX = 0
                if i%2 == 0 then
                    indexX = 1
                end
                local posX = beginX + indexX * singleItemWidth
                local posY = beginY - (math.ceil(i/2) - 1) * singleItemHeight
                local itemBg = G_addSp(cell, ccp(posX, posY), "aum_iconBg_4.png", {anchorCcp = ccp(0, 1)})
                
                -- 图标
                local sx=G_getCenterSx(G_getW(itemBg), iconWidth, 2, midWidth)
                for j = 1, 2 do
                    local iconIndex = (j - 1) * 4 + i
                    G_addSp(itemBg, ccp(sx + (j-1)*(iconWidth + midWidth), G_getH(itemBg)/2), "aum_suitIcon_"..iconIndex..".png", {anchorCcp=ccp(0.5, 0.5)})
                end
                
    
                -- 描述
                G_addLb(itemBg, ccp(G_getW(itemBg)/2, 0), getlocal("ac_jscs_itemDesc"..i), fontSize, {anchorCcp=ccp(0.5, 1)})
    
                -- 选择框
                local function checkFunc(a, b, tag)
                    -- 进度不够
                    if (acJscsVoApi:getCurScore() < vo.acCfg.maxValue) and (acJscsVoApi:getTimes() >= acJscsVoApi:getCanGetTimes()) then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jscs_lb15"),30)
                        do return end
                    end

                    if tag == self.tag then -- 取消选中
                        self.tag = nil
                    else 
                        self.tag = tag
                    end
                    self.tv:reloadData()
                end
                G_addScale9Sp(itemBg, getCenterPoint(itemBg), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(itemBg), G_getH(itemBg)), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=checkFunc, layerNum=self.layerNum, tag=i, touchNum=4} )
                local checkBg = G_addSp(itemBg, ccp(G_getW(itemBg) - 10, G_getH(itemBg) -5), "ac_jscs_selectBg.png", {anchorCcp=ccp(1, 1), opacity=0})
                if self.tag == i then -- 选中的
                    G_addScale9Sp(itemBg, getCenterPoint(itemBg), "aum_inherit_select2.png", CCRect(20, 40, 1, 1), CCSizeMake(G_getW(itemBg) + 15, G_getH(itemBg) + 15), {anchorCcp=ccp(0.5, 0.5)} )
                end
            end
        end
    else
        local bgStr = "ac_jscs_itemBg.png"
        G_addSp(cell, ccp(self.tvW/2, cellH/2), bgStr, {anchorCcp = ccp(0.5, 0.5)})    
    end

end

function acJscsSelectSD:updateUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acJscsSelectSD:dispose()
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
