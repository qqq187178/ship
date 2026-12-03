acHhjjRewardDialog = smallDialog:new()
function acHhjjRewardDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 600
    nc.thisH = 800

    return nc
end

function acHhjjRewardDialog:init(layerNum, callBack, six)
    
    self.layerNum = layerNum
    self.callBack=callBack
    self.curTabIdx=six

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("ac_hhjj_lb2"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.thisW - 4,self.thisH-60-85))
    contentBg:setPosition(ccp(self.thisW / 2, 85))
    self.bgLayer:addChild(contentBg)

    local midh=(G_SH-self.thisH)*0.5
    local function nilFunc()
    end
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_btn14.png",CCRect(10, 10, 1, 1),nilFunc)
    topBg:setTouchPriority(-(self.layerNum-1)*20-220)
    local rect=CCSizeMake(640,midh)
    topBg:setContentSize(rect)
    topBg:setOpacity(0)
    topBg:setAnchorPoint(ccp(0,0))
    topBg:setPosition(ccp(0,self.thisH))
    self.bgLayer:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_btn14.png",CCRect(10, 10, 1, 1),nilFunc)
    bottomBg:setTouchPriority(-(self.layerNum-1)*20-220)
    local rect=CCSizeMake(640,midh)
    bottomBg:setContentSize(rect)
    bottomBg:setOpacity(0)
    bottomBg:setAnchorPoint(ccp(0,1))
    bottomBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(bottomBg)


    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",closeFun,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-3)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView(id, callBack)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function acHhjjRewardDialog:initTableView(id, callBack)
    local vo=acHhjjVoApi:getAcVo()
    local cfg=vo.acCfg

    local len=#cfg.fundList[self.curTabIdx]
    local numTb=vo.get[self.curTabIdx]
    self.selTb={}
    for k,v in pairs(numTb) do
        self.selTb[k]=v[2]
    end
    self.oldSelTb=G_clone(self.selTb)

    self.tvW=self.thisW
    self.tvH=self.thisH-55-80
    self.tvLen=len
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    local function getCellHFun(idx)
        return self:getTvH(idx)
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,85), self.layerNum+1, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, 136, self.tvLen, {getCellHFun=getCellHFun})

    local function sureFun()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.hhjj then
                acHhjjVoApi:updateData(sData.data.hhjj)
                
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhjj_lb4"),30)
                if self.callBack then
                    self.callBack(self.selTb)
                end
                self:close()
            end
        end
        for k,v in pairs(self.oldSelTb) do
            if v~=self.selTb[k] then
                socketHelper:hhjj_select(self.curTabIdx, self.selTb, realSwitchSubTab)
                return
            end
        end
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum+1, ccp(self.tvW*0.5, 5), getlocal("dailyAnswer_tab1_btn"), "ac_common_btn7.png", "ac_common_btn8.png", sureFun, {anchorCcp=ccp(0.5,0), touchNum=5})
end

function acHhjjRewardDialog:getTvH(idx)
    local vo=acHhjjVoApi:getAcVo()
    local cfg=vo.acCfg.fundList[self.curTabIdx][idx+1]
    local rdTb=FormatItem(cfg.r2, true, true)
    if #rdTb>6 then
        return 236
    else
        return 136
    end
end

function acHhjjRewardDialog:tvHandler(cell,idx,cellH)
    local vo=acHhjjVoApi:getAcVo()
    local cfg=vo.acCfg.fundList[self.curTabIdx][idx+1]

    local bkg=G_addScale9Sp(cell, ccp(10, cellH-5), "ac_common_infoBkg2.png", CCRect(50,40,1,1), CCSizeMake(self.tvW-20,cellH-5), {anchorCcp=ccp(0,1)} )
    bkg:setOpacity(0)
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    local itemW=90
    local sy=bkgH*0.5
    G_addSp(cell, ccp(15,cellH-25), "ac_common_titleBkg2.png", {anchorCcp=ccp(0,0.5)})
    local dayLb=G_addWrapLb(cell, ccp(25, cellH-26), getlocal("ac_hhjj_lb3",{idx+1}), G_getLS(20,18), 580, {anchorCcp=ccp(0,0.5)})

    local function selectFun(tag)
        if vo.unlock[self.curTabIdx]==1 then
            self.selTb[idx+1]=tag
            self:updateUI()
        end
        return true
    end
    local sx=5+itemW*0.5
    local rdTb=FormatItem(cfg.r2, true, true)
    for k,v in pairs(rdTb) do
        local rx=sx
        local ry=cellH-itemW-50
        if k>6 then
            rx=5+itemW*0.5+(itemW+5)*(k-7)
            ry=ry-itemW-6
        end
        G_addItem(bkg, self.layerNum+1, ccp(rx, ry), itemW-10, v, {callFun=selectFun, anchorCcp=ccp(0.5,0), touchNum=2, tag=k, isShowNum=true, isHideInfoPanelNum=true})
        if self.selTb[idx+1]==k and vo.unlock[self.curTabIdx]==1 then
            G_addSp(bkg, ccp(rx-1,ry-2), "acHhjj_kuang1.png", {anchorCcp=ccp(0.5,0)})
        end

        sx=sx+(itemW+5)
    end
end

function acHhjjRewardDialog:updateUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acHhjjRewardDialog:dispose()

    self.thisW = nil
    self.thisH = nil
    
end
