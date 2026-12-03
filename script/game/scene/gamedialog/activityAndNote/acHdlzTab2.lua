acHdlzTab2=commonDialog:new()

function acHdlzTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acHdlzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acHdlzTab2:initTableView()
    local vo=acHdlzVoApi:getAcVo()
    -- local acVo=acHdlzVoApi:getAcVo()
    local cfg=vo.acCfg

    local titleW = G_VisibleSizeWidth-40
    local titleH = 150
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
        if vo.appear == 7 or vo.appear == 8 then
            timeTime:setColor(G_textColor)
            timeLb:setColor(G_textColor)
        end
    end
    
    local desStr
    if vo and vo.appear and vo.appear > 1 then
        desStr = getlocal("ac_hdlz_tab2_desc_v"..vo.appear)
    else
        desStr = getlocal("ac_hdlz_tab2_desc")
    end
    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),desStr,22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr
        if vo and vo.appear and vo.appear > 1 then
            tabStr={"\n",getlocal("ac_hdlz_tab2_info2_v"..vo.appear),"\n",getlocal("ac_hdlz_tab2_info1_v"..vo.appear)}
        else
            tabStr={"\n",getlocal("ac_hdlz_tab2_info2"),"\n",getlocal("ac_hdlz_tab2_info1")}
        end
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local infoBtn = "ac_common_info.png"
    local infoBtnDown = "ac_common_info_down.png"
    if vo.appear and (vo.appear == 7 or vo.appear == 8 or vo.appear == 15 or vo.appear == 16) then
        infoBtn = "new_info_btn.png"
        infoBtnDown = "new_info_btn_down.png"
    end
    local menuItemDesc=GetButtonItem(infoBtn,infoBtnDown,infoBtnDown,touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    backSprie:addChild(menuDesc,1)

    self.tvLen=#cfg.taskList
    self.tvH=180
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 320 - 60), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 60))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local xxStr
    if vo and vo.appear and vo.appear > 1 then
        xxStr = getlocal("ac_hdlz_lb3_v"..vo.appear)
    else
        xxStr = getlocal("ac_hdlz_lb3")
    end
    local xxLb = GetTTFLabelWrap(xxStr, G_getLS(22,18), CCSizeMake(580, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    xxLb:setPosition(G_VisibleSizeWidth*0.5, 30)
    xxLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(xxLb)

end

function acHdlzTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acHdlzVoApi:getAcVo()
    -- local cfg=vo.acCfg.taskList[idx+1]
    -- local info=vo.task[idx+1]
    local allCfgTb=acHdlzVoApi:getTaskCfg()
    local cfg=allCfgTb[idx+1][1]
    local info=allCfgTb[idx+1][2]
    
    local curNum=info[1]
    local maxNum=cfg.num
    local curDNum=info[2]
    local maxDNum=cfg.limit
    if curDNum>=maxDNum then
        curNum=maxNum
    else
        curNum=curNum-curDNum*maxNum
    end

    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.tvH-5))
    backSprie:setPosition(ccp(20, self.tvH-5))
    backSprie:setAnchorPoint(ccp(0, 1))
    cell:addChild(backSprie)

    local bkgW=backSprie:getContentSize().width
    local bkgH=backSprie:getContentSize().height
    
    local titleBg = CCSprite:createWithSpriteFrameName("acCpkznew_list_title_bg1.png")
    titleBg:setPosition(0, bkgH-5)
    titleBg:setAnchorPoint(ccp(0, 1))
    backSprie:addChild(titleBg)
    
    local taskName=G_getTaskName(cfg.type,{curNum,maxNum})
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
    taskNameLb:setPosition(10, titleBg:getContentSize().height*0.5)
    taskNameLb:setAnchorPoint(ccp(0, 0.5))
    taskNameLb:setColor(G_ColorYellowPro)
    titleBg:addChild(taskNameLb)
    -- descLb:setColor(ccc3(101, 227, 254))
    
    local function checkTvScroll()
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            return true
        else
            return false
        end
    end
    
    local award = FormatItem(cfg.r, true, true)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(15 + (j - 1) * 90, 22))
        backSprie:addChild(icon)
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        -- numLabel:setScale(1/iconScale)
        numLabel:setPosition(icon:getContentSize().width - 10, 0)
        icon:addChild(numLabel, 1)
    end
    
    local btnType = 1 --1前往 2可领取 3已领取 4购买
    local btnStr = getlocal("activity_heartOfIron_goto")
    if curNum>=maxNum and curDNum<maxDNum then -- 可领取且未领取
        btnStr = getlocal("daily_scene_get")
        btnType = 2
    elseif curDNum>=maxDNum then --已领取
        btnStr = getlocal("activity_hadReward")
        btnType = 3
    end
    if cfg.type=="hf" then
        btnStr=getlocal("buy")
        btnType=4
    end
    
    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        if(btnType == 1)then
            G_goToDialog(cfg.type, self.layerNum + 1, true)
        elseif(btnType == 2)then
            local function getRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                     acHdlzVoApi:updateData(sData.data.hdlz)
                     G_dadian2("ac_hdlz_task_"..cfg.index,1)
                     FormatItem2(sData.data.hdlz.reward,true,true)
                     self:updateUI()
                end
            end
            socketHelper:hdlz_task(cfg.index, getRewardCallback)
        elseif btnType==4 then

            local function callFun(buyNum)
                local function getRewardCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                         acHdlzVoApi:updateData(sData.data.hdlz)
                         playerVoApi:setGems(playerVoApi:getGems()-cfg.num*buyNum)
                         G_dadian2("ac_hdlz_task_"..cfg.index,1)
                         FormatItem2(sData.data.hdlz.reward,true,true)
                         self:updateUI()
                    end
                end
                socketHelper:hdlz_task(cfg.index, getRewardCallback, buyNum)
            end
            

            local function sureToBuyHandler(buyNum)
                local function okHandler()
                    callFun(buyNum)
                end
                -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("ac_jhxg_lb4",{cfg.num*buyNum}),nil,self.layerNum+1)
                G_checkGem(cfg.num,getlocal("ac_jhxg_lb4",{cfg.num*buyNum}),self.layerNum,okHandler)
            end

            local price = cfg.num
            local td = acHdlzBuyDialog:new()
            local minNum = 1
            local leftNum = maxDNum - curDNum -- 剩余购买数量
            td:init(self.layerNum+1,sureToBuyHandler,minNum,leftNum,price)

        end
    end
    local btnItem
    if btnType==1 or btnType==4 then
        btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, " ", G_t8)
    else
        btnItem = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", listBtnCallback, nil, " ", G_t8)
    end
    btnItem:setScaleX(140 / btnItem:getContentSize().width)
    btnItem:setScaleY(63 / btnItem:getContentSize().height)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(490, 45))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    backSprie:addChild(btnMenu)
    
    local btnLabel = GetTTFLabel(btnStr, 25)
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(490, 45)
    backSprie:addChild(btnLabel, 1)

    local btnStr
    if vo and vo.appear and vo.appear > 1 then
        btnStr = getlocal("ac_hdlz_lb1_v"..vo.appear,{curDNum,maxDNum})
        if vo.appear >= 9 then
            btnStr = getlocal("ac_hdlz_lb1_v9",{curDNum,maxDNum})
        end
    else
        btnStr = getlocal("ac_hdlz_lb1",{curDNum,maxDNum})
    end
    local btnLabel = GetTTFLabel(btnStr, G_getLS(22,18))
    btnLabel:setAnchorPoint(ccp(1, 0.5))
    btnLabel:setPosition(560, 100)
    backSprie:addChild(btnLabel, 1)
    
    if(btnType == 3)then --已领取
        btnItem:setEnabled(false)
    elseif btnType==4 and curDNum>=maxDNum then
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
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

function acHdlzTab2:updateUI()
    local acVo = acHdlzVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acHdlzTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
