acHhzfJoinSD = smallDialog:new()

function acHhzfJoinSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}

    self.thisW=544
    self.thisH=680
	return nc
end

function acHhzfJoinSD:dispose()
    self.tableIndex = nil
    for k,v in pairs(self.allTabs) do
        self.allTabs[k]=nil
    end
    self.allTabs={}
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer=nil
    end
    self = nil
end

function acHhzfJoinSD:init(layerNum, isBaoMing, callFun)
    self.callFun = callFun
    self.isBaoMing = isBaoMing
    self.layerNum = layerNum
    self.tableIndex = 1
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.thisW, self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 20,self.bgSize.height - 10))
    dialogBg:addChild(closeBtn)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("activity_hhzf_title"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    local vo = acHhzfVoApi:getVo()
    if base.serverTime < (vo.et-3600*48) then
        self:addTabBtn()
    end

    local fightState,curSelectIdx = acHhzfVoApi:curFightState()
    self.curSelectIdx = curSelectIdx

    local topBkg = G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-125), "ac_hhzf_join_title_bkg.png", CCRect(12, 12, 1, 1), CCSizeMake(self.thisW-20, 35), {anchorCcp=ccp(0.5,1), childNum=1})
    self.descLb1 = G_addWrapLb(topBkg, ccp(10, G_getH(topBkg)*0.5), getlocal("ac_hhzf_join_desc"), 20, G_getW(topBkg)-20, {anchorCcp=ccp(0, 0.5), lbType="center"})
    self.topBkg = topBkg

    self.descLb2=G_addWrapLb(self.bgLayer, ccp(self.thisW*0.5, 120), getlocal("ac_hhzf_join_desc2"), 20, self.thisW-10, {anchorCcp=ccp(0.5, 0.5), lbType="center",fColor = G_ColorEquipOrange}) 

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, 350),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,150))
    self.bgLayer:addChild(self.tv,5)


    local function gotoFun()
        local function baoMingFun()
            if G_checkClickEnable()==false then
                do return end
            end
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data then
                    acHhzfVoApi:updateSpecialData(sData.data)
                    self.callFun()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_join_success"),30)
                    self:close()
                end
            end
            socketHelper:seawar_apply(self.curSelectIdx, realSwitchSubTab)
        end
        local function changeFun()
            if G_checkClickEnable()==false then
                do return end
            end
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data then
                    acHhzfVoApi:updateSpecialData(sData.data)
                    FormatItem2(sData.data.reward, true, true)
                    self.callFun()
                    self:close()
                end
            end
            socketHelper:seawar_change(self.curSelectIdx, realSwitchSubTab)
        end
        if self.curSelectIdx==nil or self.curSelectIdx==curSelectIdx then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_join_tips2"),30)
            return
        end
        if self.isBaoMing==true then
            baoMingFun()
            return
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),changeFun,getlocal("dialog_title_prompt"),getlocal("ac_hhzf_join_tips"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end
    self.sureBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 80), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", gotoFun, {anchorCcp=ccp(0.5,1), childNum=4, touchNum=3})
end

function acHhzfJoinSD:eventHandler(handler,fn,idx,cel)
    local cfg = acHhzfVoApi:getCfg()
    if fn=="numberOfCellsInTableView" then
        return #cfg.openTime
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW, 95)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo=acHhzfVoApi:getAcVo()
        local cfg=acHhzfVoApi:getCfg()
        local startTime = G_getWeeTs(base.serverTime)+cfg.openTime[idx+1]

        local backBg = G_addSp(cell, ccp(10, 90), "ac_hhzf_join_cell_bkg.png", {anchorCcp=ccp(0, 1)})
        G_addLb(backBg, ccp(50, G_getH(backBg)*0.5), idx+1, 26, {anchorCcp=ccp(0.5, 0.5)})
        local timeLb = G_addLb(backBg, ccp(150,30), G_getDateStr(startTime), 24, {anchorCcp=ccp(0, 0.5)})
        local selectLb = G_addLb(backBg, ccp(self.thisW-80,30), getlocal("ac_hhzf_join_select1"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(227,139,105)})
        
        if self.tableIndex==1 then
            local colorTb={ccc3(75,226,125),ccc3(227,139,105),ccc3(249,78,65),ccc3(249,78,65)}
            local teamNum = 1
            for k,v in pairs(cfg.statusNum) do
                if vo.applyinfo[idx+1] and vo.applyinfo[idx+1]>=v then
                    teamNum = k
                end
            end
            local titleBkg = G_addSp(backBg, ccp(0,G_getH(backBg)), "ac_hhzf_join_title_bkg"..teamNum..".png", {anchorCcp=ccp(0,1), childNum=1})
            local stateLb = G_addLb(titleBkg, ccp(G_getW(titleBkg)-10,G_getH(titleBkg)*0.5), getlocal("ac_hhzf_join_state"..teamNum), G_getLS(20,18), {anchorCcp=ccp(1, 0.5), fColor=colorTb[teamNum]})
            G_addLb(titleBkg, ccp(G_getPx(stateLb)-G_getW(stateLb)-2, G_getPy(stateLb)), getlocal("ac_hhzf_join_state0"), G_getLS(20,18), {anchorCcp=ccp(1, 0.5)})
            local lbColor = ccc3(227,139,105)
            if base.serverTime>startTime-cfg.signupDeadline then
                selectLb:setString(getlocal("ac_hhzf_join_select4"))
                lbColor=ccc3(249,78,65)
            elseif self.curSelectIdx and self.curSelectIdx==idx+1 then
                selectLb:setString(getlocal("ac_hhzf_join_select2"))
                lbColor = ccc3(75,226,125)
            elseif teamNum==4 then
                selectLb:setString(getlocal("ac_hhzf_join_select3"))
                lbColor=G_ColorGray2
            else
                selectLb:setString("")
                local function selectFun(tag)
                    self.curSelectIdx = tag
                    self:updataUI()
                end
                G_addBtn(backBg, self.layerNum, ccp(self.thisW-90,30), getlocal("dailyAnswer_tab1_btn"), "newUI_btn4.png", "newUI_btn4.png", selectFun, {anchorCcp=ccp(0.5,0.5), childNum=4, touchNum=3, tag=idx+1, scale=0.8})
            end
            selectLb:setColor(lbColor)
            self.descLb1:setString(getlocal("ac_hhzf_join_desc"))
        else
            startTime = startTime+24*3600
            timeLb:setString(G_getDateStr(startTime))
            timeLb:setPositionY(G_getH(backBg)*0.5)
            selectLb:setPositionY(G_getH(backBg)*0.5)
            self.descLb1:setString(getlocal("ac_hhzf_join_tab2_desc"))
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end


function acHhzfJoinSD:addTabBtn()
    local curDayTime = G_getWeeTs(base.serverTime)
    for i = 1, 2 do
        local tabBtn = CCMenu:create()
        local tabBtnItem
        tabBtnItem = CCMenuItemImage:create("ac_hhzf_tab2.png", "ac_hhzf_tab1.png","ac_hhzf_tab1.png")
        tabBtnItem:setPosition(0,0)
        tabBtnItem:setScale(0.86)
        tabBtn:addChild(tabBtnItem)
        tabBtnItem:setTag(i)
        tabBtnItem:setAnchorPoint(CCPointMake(0,0))
        local function tabClick()
            self.tableIndex = i
            self:updataUI()
            for k,v in pairs(self.allTabs) do
                if v:getTag() == self.tableIndex then
                   v:setEnabled(false)
                else
                   v:setEnabled(true)
                end
            end
        end
        tabBtnItem:registerScriptTapHandler(tabClick)
        if i==2 then
            curDayTime = curDayTime+24*3600
        end
        local btnstr = "ac_hhzf_join_tab"..i
        local btnlb = G_addWrapLb(tabBtnItem, ccp(tabBtnItem:getContentSize().width /2, tabBtnItem:getContentSize().height /2), getlocal(btnstr,{ G_getDateStr(curDayTime,nil,true)}), G_getLS(22, 18), tabBtnItem:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        tabBtn:setPosition(9+(i-1) * 270, self.bgSize.height -110)
        tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        tabBtn:setBSwallowsTouches(true)
        if self.tableIndex == i then
            tabBtnItem:setEnabled(false)
        else
            tabBtnItem:setEnabled(true)
        end
        self.allTabs[i] = tabBtnItem
        self.bgLayer:addChild(tabBtn)
    end
end

function acHhzfJoinSD:updataUI()
    if self and self.tv ~= nil then 
        self.tv:reloadData()
    end
    if self.tableIndex==1 then
        if self.topBkg then
            self.descLb2:setVisible(true)
            self.sureBtn:setVisible(true)
            self.sureBtn:setEnabled(true)
        end
    else
        if self.topBkg then
            self.descLb2:setVisible(false)
            self.sureBtn:setVisible(false)
            self.sureBtn:setEnabled(false)
        end
    end
end


