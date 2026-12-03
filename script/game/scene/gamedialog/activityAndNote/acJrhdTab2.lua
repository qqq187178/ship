acJrhdTab2 ={}
function acJrhdTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acQdzl/acQdzlImg1")

    return nc;
end

function acJrhdTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local vo=acJrhdVoApi:getAcVo()
    local function touchLuaSpr()
        self.touchDialogBg:setPosition(ccp(9999,0))
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-10)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9990,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    local bkgSp = G_addSp(touchDialogBg, ccp(G_SW/2, G_SH/2), "acQdzl_rBg.png", {anchorCcp=ccp(0.5,0.5),childNum=8,layerNum=self.layerNum,touchNum=12})
    local bkgH=G_getH(bkgSp)
    local bkgW=G_getW(bkgSp)

    local titleLb = GetTTFLabel(getlocal("ac_snowman_lab3"),25)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(bkgW*0.5,bkgH-50)
    titleLb:setColor(ccc3(255, 255, 228))
    bkgSp:addChild(titleLb)

    local resourceLb=GetTTFLabelWrap(getlocal("ac_jrhd_lb12",{vo.sharenum}),20,CCSizeMake(530,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    resourceLb:setAnchorPoint(ccp(0.5, 1))
    resourceLb:setPosition(bkgW*0.5,bkgH-87)
    resourceLb:setColor(ccc3(227, 191, 108))
    bkgSp:addChild(resourceLb)
    self.rewardDescLb=resourceLb

    self.rewardLbTb={}
    for ii=1,3 do
        local icon=CCSprite:createWithSpriteFrameName("ac_jrhd_item"..(4-ii)..".png")
        icon:setAnchorPoint(ccp(0.5,0))
        icon:setPosition(bkgW*0.25*ii,bkgH-230)
        bkgSp:addChild(icon, 1)
        local lightSp = G_addSp(icon, getCenterPoint(icon), "ac_jrhd_light.png", {anchorCcp=ccp(0.5,0.5), childNum=-1})

        local numBg = G_addSp(bkgSp, ccp(icon:getPositionX(), icon:getPositionY()-6), "ac_jrhd_numBg.png", {anchorCcp=ccp(0.5,0), childNum=2})
        local numLb=GetTTFLabel("",20)
        numLb:setAnchorPoint(ccp(0.5,0.5))
        numLb:setPosition(getCenterPoint(numBg))
        numBg:addChild(numLb, 2)


        self.rewardLbTb[ii]=numLb
    end

    local buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",touchLuaSpr,1,getlocal("confirm"),25)
    buyItem:setAnchorPoint(ccp(0.5,1))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(bkgW*0.5, 0)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-20)
    bkgSp:addChild(buyBtn)

    self:initTableView()
    return self.bgLayer
end

function acJrhdTab2:initTableView()
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(G_SW/2,0),{anchorCcp=ccp(0.5,0), childNum=0})

    self:initTitle()
end

function acJrhdTab2:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titleH = 150
    local vo = acJrhdVoApi:getAcVo()

    -- local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    -- backSprie:setAnchorPoint(ccp(0,1))
    -- backSprie:setContentSize(CCSizeMake(titleW, titleH))
    -- backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    -- self.bgLayer:addChild(backSprie,2)

    -- local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    -- timeTime:setAnchorPoint(ccp(0.5,1))
    -- timeTime:setColor(G_ColorYellowPro)
    -- timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    -- backSprie:addChild(timeTime,3)
    -- if vo then
    --   local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt-24*3600)
    --   local timeLb=GetTTFLabel(timeStr,24)
    --   timeLb:setAnchorPoint(ccp(0.5,1))
    --   timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
    --   backSprie:addChild(timeLb,3)
    --   timeLb:setColor(G_ColorYellow)
    -- end

    -- local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_jrhd_tab2_desc"),22,kCCTextAlignmentLeft)
    -- desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    -- desLabel:setMaxDisToBottomOrTop(70)
    -- desLabel:setAnchorPoint(ccp(0,0))
    -- desLabel:setPosition(ccp(10, 5))
    -- backSprie:addChild(desLabel,5)

    -- local function touch(tag,object)
    --     local sd=smallDialog:new()
    --     local tabStr={"\n",getlocal("ac_jrhd_tab2_info3"),"\n",getlocal("ac_jrhd_tab2_info2"),"\n",getlocal("ac_jrhd_tab2_info1")}
    --     local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
    --     sceneGame:addChild(dialogLayer,self.layerNum+1)
    --     dialogLayer:setPosition(ccp(0,0))
    -- end
    -- local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    -- menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- local menuDesc=CCMenu:createWithItem(menuItemDesc)
    -- menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    -- menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    -- backSprie:addChild(menuDesc,1)
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, G_SH-193), 3, "ac_jrhd_tab2_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {vo.acCfg.shareGetLimit}}, touchNum=8})


    self.len=#vo.taskList
    self.taskSort = self:sortTaskFunc()
    local tvY = 135
    self.cellH = 165
    self.tvH=G_SH-tvY-220
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth, self.tvH),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0, tvY))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv, 1)
    self.tv=tv

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, tvY+self.tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 50), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})

    --------------------------
    local function drawFun(object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jrhd and self and self.bgLayer then
                self:dadian(1)
                acJrhdVoApi:updata(sData.data.jrhd)
                self:updateUI()

                FormatItem2(sData.data.jrhd.reward,false,true)
                self.rewardDescLb:setString(getlocal("ac_jrhd_lb12",{sData.data.jrhd.getnum}))

                local rd=sData.data.jrhd.reward
                self.rewardLbTb[1]:setString("x0")
                self.rewardLbTb[2]:setString("x0")
                self.rewardLbTb[3]:setString("x0")
                for k1,v1 in pairs(rd) do
                    if v1.jrhd then
                        local num1=v1.jrhd.jrhd_a1
                        local num2=v1.jrhd.jrhd_a2
                        local num3=v1.jrhd.jrhd_a3
                        if num1 then
                            self.rewardLbTb[3]:setString("x"..num1)
                        end
                        if num2 then
                            self.rewardLbTb[2]:setString("x"..num2)
                        end
                        if num3 then
                            self.rewardLbTb[1]:setString("x"..num3)
                        end
                    end
                end
                self.touchDialogBg:setPosition(ccp(0,0))
            end
        end
        socketHelper:jrhd_sharerwd(realSwitchSubTab)
    end
    local bntnStr=getlocal("ac_anniversary2_btn_get")
    -- if vo.sharenum and vo.sharenum>0 then
    --     bntnStr=getlocal("ac_allianceshare_lab4",{vo.sharenum})
    -- end
    local buyItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",drawFun,1,bntnStr,25)
    buyItem:setAnchorPoint(ccp(0.5,0.5))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(G_VisibleSizeWidth*0.5,60)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(buyBtn, 1)
    self.drawBtn=buyItem

    local drawLb = GetTTFLabel(getlocal("ac_jrhd_lb1",{0,0}),G_getLS(22,18))
    drawLb:setAnchorPoint(ccp(0.5,0.5))
    drawLb:setPosition(G_VisibleSizeWidth*0.5, 102)
    self.bgLayer:addChild(drawLb, 1)
    self.drawLb=drawLb

    self:updateUI()
end

function acJrhdTab2:sortTaskFunc()
    local vo=acJrhdVoApi:getAcVo()

    local retTb = {}
    for k, v in pairs(vo.taskList) do
        local taskIndex = k
        local taskInfo = vo.task[k]
        local sortIndex = taskIndex

        if taskInfo[3] == 1 then -- 能领奖的
            sortIndex = taskIndex
        elseif taskInfo[3] == 2 then -- 领过奖的
            sortIndex = taskIndex+1000
        else -- 前往
            sortIndex = taskIndex+100
        end

        table.insert(retTb, {k, taskInfo, v, sortIndex})
    end

    local function sortFunc(a,b)
        if a and b and a[4] and b[4] then
            return a[4]<b[4]
        end
    end
    table.sort(retTb,sortFunc)

    return retTb
end

function acJrhdTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.len
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.cellH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acJrhdVoApi:getAcVo()
    local cellData=self.taskSort[idx+1]
    local sInfo=cellData[2]
    local shopTb=cellData[3][sInfo[1]]

    local cellH=self.cellH-5

    local titleBgStr = "newUI_taskTitleBg.png"
    local taskBgStr = "bagItemBg2.png"
    local bgRect = CCRect(285, 100, 10, 5)

    local cellBkg = G_addScale9Sp(cell, ccp(G_SW/2, cellH), taskBgStr, bgRect, CCSizeMake(G_SW-20, cellH-5), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})
    local bkgW=G_getW(cellBkg)
    local bkgH=G_getH(cellBkg)
    local taskTitleBkg = G_addSp(cellBkg, ccp(2, bkgH-3), titleBgStr, {anchorCcp=ccp(0, 1), childNum=2})

    local taskDesc = G_getTaskName(shopTb.type,{sInfo[2],shopTb.num})
    if shopTb.type=="gb" then
        taskDesc = getlocal("ac_jrhd_lb14",{sInfo[2],shopTb.num})
    end
    local titleLb = GetTTFLabelWrap(taskDesc,G_getLS(20,16),CCSizeMake(580,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)

    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(ccp(15, G_getH(taskTitleBkg)/2))
    taskTitleBkg:addChild(titleLb)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end

    local iconW=100
    local rdTb=FormatItem(shopTb.r,true,true)
    for k1,v1 in pairs(rdTb) do
        local icon, iconScale = G_getItemIcon(v1, iconW, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(10+(iconW+5)*(k1-1),10)
        cellBkg:addChild(icon)

        if v1.type == "p" then
            G_showPropDetail2(v1.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(v1.num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width-10, 5)
        icon:addChild(numLabel)
    end

    local function gotoFun(tag,object)
        if checkTvScroll()==true then
            self:dadian(2)
            G_goToDialog(shopTb.type,self.layerNum+1,true)
        end
    end

    local function drawFun(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jrhd and self and self.bgLayer then
                self:dadian(3)
                acJrhdVoApi:updata(sData.data.jrhd)
                FormatItem2(sData.data.jrhd.reward,true,true)
                self:updateUI()
            end
        end
        if checkTvScroll()==true then
            socketHelper:jrhd_treward(self.taskSort[tag][1],self.taskSort[tag][2][1],realSwitchSubTab)
        end
    end
    local buyItem
    if sInfo[3]==1 then
        buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",drawFun,idx+1,getlocal("ac_anniversary2_btn_get"),25)
    elseif sInfo[3]==2 then
        buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",drawFun,idx+1,getlocal("ac_anniversary2_btn_got"),25)
    else
        buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",gotoFun,idx+1,getlocal("ac_lighttower_tab1_btn2"),25)
    end
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(G_getW(cellBkg)-8,15)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    cellBkg:addChild(buyBtn)

    if sInfo[3]==2 then
        buyItem:setEnabled(false)
    end

    for i=1,shopTb.maxNum do
      local picName="acCM_mouse_t1.png"
      if i<=sInfo[1] then
          picName="acCM_mouse_t2.png"
      end
      local picSp=CCSprite:createWithSpriteFrameName(picName)
      cellBkg:addChild(picSp)
      picSp:setAnchorPoint(ccp(1,0))
      local oneW=picSp:getContentSize().width+2
      local tw=oneW*shopTb.maxNum
      local sx=buyBtn:getPositionX()
      picSp:setPosition(sx-oneW*(i-1),80)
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

function acJrhdTab2:updateUI(isNoResetTv)
    if self.tv then
        self.taskSort = self:sortTaskFunc()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        local vo=acJrhdVoApi:getAcVo()
        if vo.sharenum and vo.sharenum>0 then
            self.drawBtn:setEnabled(true)
        else
            self.drawBtn:setEnabled(false)
        end

        self.drawLb:setString(getlocal("ac_jrhd_lb1",{vo.acCfg.shareGetLimit-vo.daynum,vo.acCfg.shareGetLimit}))
    end
end

function acJrhdTab2:dadian(type)
    do return end
    local events={}
    local oneKey="ac_jrhd_"..type
    events[oneKey]={type=2,value=1}
    G_dadian(events)
end

function acJrhdTab2:dispose()
    G_rp("public/acQdzl/acQdzlImg1")
    G_rj("public/ac_newBkg.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
        self=nil
    end
end
