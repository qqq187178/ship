aiTroopsXYDialog = smallDialog:new()
function aiTroopsXYDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = G_SW - 40
    nc.thisH = 600
    

    return nc
end

function aiTroopsXYDialog:init(layerNum, callBack)
    
    self.layerNum = layerNum
    self.callBack=callBack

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
    
    local titleLb = GetTTFLabel(getlocal("aiTroops_lb40"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        if self.callBack then
            self.callBack()
        end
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
function aiTroopsXYDialog:initTableView()
    local tvBkg=G_addSp_noPlist(self.bgLayer, "public/aiTroops/aiBkg6.jpg", ccp(self.thisW*0.5, self.thisH-50), {anchorCcp=ccp(0.5,1)})
    tvBkg:setScaleX((self.thisW-10)/G_getW(tvBkg))

    self.tvW=self.thisW
    self.tvH=300
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
end

function aiTroopsXYDialog:tvHandler(cell,idx,cellH)
    G_addSp(cell, ccp(5, cellH-30), "ac_common_titleBkg2.png", {anchorCcp=ccp(0,0.5)})
    G_addLb(cell, ccp(20, cellH-30), getlocal("aiTroops_lb42"), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})

    local getItemTb=FormatItem( aiTroopsCfg.p4[1].reward, true, true)
    local sx=G_getCenterSx(self.thisW,80,#getItemTb,10)
    for k,v in pairs(getItemTb) do
        G_addItem(cell, self.layerNum, ccp(sx+(k-1)*90,cellH-120), 80, v, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=true})
    end

    local costCfg=aiTroopsCfg.wishNeed[1]
    local costItem=FormatItem(costCfg.r)[1]
    local hasNum=aiTroopsVoApi:getAiNum(costItem.key)
    local costNum=aiTroopsCfg.wishNeed[1].r.at[1].exp

    local function xyHandler(tag)
        local cNum=tag==1 and costNum or costNum*10
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                AITroopsFleetVoApi:updateVo(sData.data)

                FormatItem2(sData.data.reward, false, true)
                self:updateUI()
                if self.callBack then
                    self.callBack()
                end
            end
        end
        if hasNum<cNum then 
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb90"),30)
        else
            print(tag)
            socketHelper:aitroop_wish(tag, realSwitchSubTab)
        end
    end

    local btnX1=self.tvW*0.25
    local btnX2=self.tvW*0.75
    local btnY=80
    local addlbx=-5
    local lbY=90
    G_addSp(cell, ccp(btnX1+addlbx,lbY), costItem.pic, {anchorCcp=ccp(1,0.5), scale=0.4})
    G_addLb(cell, ccp(btnX1+addlbx, lbY), FormatNumber(costNum), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    G_addBtn(cell, self.layerNum, ccp(btnX1,btnY), getlocal("aiTroops_lb37"), "ac_common_btn7.png", "ac_common_btn8.png", xyHandler, {touchNum=5, anchorCcp=ccp(0.5,1), tag=1})

    G_addSp(cell, ccp(btnX2+addlbx,lbY), costItem.pic, {anchorCcp=ccp(1,0.5), scale=0.4})
    G_addLb(cell, ccp(btnX2+addlbx, lbY), FormatNumber(costNum*10), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    G_addBtn(cell, self.layerNum, ccp(btnX2,btnY), getlocal("aiTroops_lb38"), "ac_common_btn7.png", "ac_common_btn8.png", xyHandler, {touchNum=5, anchorCcp=ccp(0.5,1), tag=10})
    
end

function aiTroopsXYDialog:updateUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function aiTroopsXYDialog:dispose()
    self.thisW = nil
    self.thisH = nil
end
