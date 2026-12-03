aiTroopsXiLianDialog = smallDialog:new()
function aiTroopsXiLianDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = G_SW - 40
    nc.thisH = 836
    

    return nc
end

function aiTroopsXiLianDialog:init(layerNum, callBack, aiVo)
    
    self.layerNum = layerNum
    self.callBack=callBack
    self.aiVo=aiVo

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
    
    local titleLb = GetTTFLabel(getlocal("aiTroops_lb25"), 23)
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
function aiTroopsXiLianDialog:initTableView()
    self.tvW=self.thisW
    self.tvH=self.thisH-50
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
end

function aiTroopsXiLianDialog:tvHandler(cell,idx,cellH)
    local function infoHandler()
        local sd=aiTroopsXiLianInfoDialog:new()
        sd:init(self.layerNum+1, self.aiVo)
    end
    local sy=cellH-30
    G_addBtn(cell, self.layerNum, ccp(self.tvW-35, sy), "", "new_info_btn.png","new_info_btn_down.png", infoHandler, {scale=0.8, childNum=2, touchNum=5, anchorCcp=ccp(0.5,0.5), touchNum=5})

    local sy=sy-55
    G_addSp(cell, ccp(5,sy), "ac_common_titleBkg2.png", {anchorCcp=ccp(0,0.5)})
    G_addLb(cell, ccp(20, sy), getlocal("aiTroops_lb52"), 22, {anchorCcp=ccp(0,0.5)})
    sy=sy-25
    self:getSkillCard(cell, 1, 160, sy)
    sy=sy-190
    G_addSp(cell, ccp(5,sy), "ac_common_titleBkg2.png", {anchorCcp=ccp(0,0.5)})
    G_addLb(cell, ccp(20, sy), getlocal("aiTroops_lb53"), 22, {anchorCcp=ccp(0,0.5)})
    sy=sy-25
    local xxbkg=self:getSkillCard(cell, 2, 160, sy)
    sy=sy-160
    self:getSkillCard(cell, 3, 160, sy)

    if xxbkg==nil then
        G_addLb(cell, ccp(self.tvW*0.5, sy+20), getlocal("aiTroops_lb54"), G_getLS(26,22), {anchorCcp=ccp(0.5,0.5)})
    end

    local oneCost=aiTroopsCfg.xilianCost[1].cost
    local costData=self.aiVo.aiCfg.xilianNeed
    local costItem=FormatItem(costData)[1]
    local hasNum=aiTroopsVoApi:getAiNum(costItem.key)

    local buyNum=costItem.num-hasNum
    local costGem=0
    if buyNum>0 then
        costGem=buyNum*oneCost
    end
    
    G_addSp(cell, ccp(20,60), costItem.pic, {anchorCcp=ccp(0,0.5), scale=0.6})
    G_addLb(cell, ccp(80, 60), getlocal("aiTroops_lb27",{hasNum}), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    
    local btnSx=500
    local btnSy=65
    local fColor=buyNum>0 and G_ColorRed or G_ColorWhite
    G_addSp(cell, ccp(btnSx,btnSy+20), costItem.pic, {anchorCcp=ccp(1,0.5), scale=0.5})
    G_addLb(cell, ccp(btnSx, btnSy+20), "x"..costItem.num, G_getLS(20,16), {fColor=fColor, anchorCcp=ccp(0,0.5)})

    local function xlFun( ... )
        local function sendFun()
            local function realSwitchSubTab(fn,data)
                local diffGems = playerVoApi:getGems()-costGem
                playerVoApi:setValue("gems",diffGems)
                self:updateData(data)
            end
            
            socketHelper:aitroop_succinct(self.aiVo.aid, costGem, realSwitchSubTab)
        end
        if buyNum>0 then
            local function buyFun()
                sendFun()
            end
            G_checkGem(costGem,getlocal("aiTroops_lb79",{costGem}),self.layerNum,buyFun)
        else
            sendFun()
        end
    end


    G_addBtn(cell, self.layerNum, ccp(btnSx,btnSy), getlocal("aiTroops_lb8"), "ac_common_btn5.png", "ac_common_btn6.png", xlFun, {touchNum=5, anchorCcp=ccp(0.5,1)})
end

function aiTroopsXiLianDialog:getSkillCard(cell,idx,cellH,sy)
    local skillInfo=self.aiVo:getSkillData(idx)
    if skillInfo then
        local skillLevel=skillInfo.lv
        local skillId=skillInfo.skillId
        local skillName=skillInfo.name
        local skillDesc=skillInfo.desc
        local odlName=self.aiVo:getSkillData(1).name

        local bkg=G_addScale9Sp(cell, ccp(10, sy), "ac_common_infoBkg2.png", CCRect(50,40,1,1), CCSizeMake(self.tvW-20,cellH-5), {anchorCcp=ccp(0,1)} )
        local bkgW=G_getW(bkg)
        local bkgH=G_getH(bkg)

        G_addSp(bkg, ccp(20,bkgH*0.5), G_iconBgTb[skillInfo.quality], {scale=0.8, anchorCcp=ccp(0,0.5)})
        local icon=G_addSp(bkg, ccp(10,bkgH*0.5), skillInfo.cfg.icon, {anchorCcp=ccp(0,0.5)})
        local nameLb=G_addWrapLb(bkg, ccp(120, bkgH-35), skillName, G_getLS(20,16), 350, {fColor=G_ColorAiTb[skillInfo.quality], anchorCcp=ccp(0,0.5)})
        local descLb=G_addWrapLb(bkg, ccp(120, bkgH*0.4), skillDesc, G_getLS(20,16), 350, {anchorCcp=ccp(0,0.5)})
        local function xilianFun()
            local function realSwitchSubTab(fn,data)
                self:updateData(data)
            end
            local function sureFun()
                socketHelper:aitroop_exskill(self.aiVo.aid, idx-1, realSwitchSubTab)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("aiTroops_lb70", {odlName, skillName}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        end
        if idx>1 then
            G_addBtn(bkg, self.layerNum, ccp(bkgW-10, cellH*0.5), "", "ac_common_refresh.png", "ac_common_refresh.png", xilianFun, {anchorCcp=ccp(1,0.5), touchNum=5})
        end
        return bkg
    end
end

function aiTroopsXiLianDialog:updateData(data)
    local vo=AITroopsFleetVoApi:getAiTroopsVo()

    local ret,sData=base:checkServerData(data)
    if ret==true and sData.data then
        AITroopsFleetVoApi:updateVo(sData.data)
    end

    for k,v in pairs(vo.troops) do
        print(v.aid, self.aiVo.aid)
        if v.aid==self.aiVo.aid then
            self.aiVo=v
        end
    end
    self:updateUI()

    if self.callBack then
        self.callBack(self.aiVo)
    end
end

function aiTroopsXiLianDialog:updateUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function aiTroopsXiLianDialog:dispose()
    self.thisW = nil
    self.thisH = nil
end
