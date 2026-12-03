acDbzbTab3=commonDialog:new()

function acDbzbTab3:new(gotoFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.gotoFun=gotoFun

    if G_isPressedPkg()==false then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    end
    return nc
end

function acDbzbTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acDbzbTab3:initTop()
    local vo=acDbzbVoApi:getAcVo()
    local cfg=acDbzbVoApi:getAcCfg()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et-3600*24)
    local rankProp = FormatItem(acDbzbVoApi:getAcCfg("rankProp"))[1]

    G_addLb(self.bgLayer,ccp(G_SW*0.5,G_SH-180),timeStr,25,{anchorCcp=ccp(0.5,0.5)})

    local paramTb={{rankProp.name},{},{}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, G_SH-180), 3, "ac_dbzb_tab3_info",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})
    
    local bkgSp=G_addSp_noPlist(self.bgLayer, "public/acdbzb/ac_dbzb_tab3_bkg.jpg", ccp(0,G_SH-160), {anchorCcp=ccp(0,1), childNum=0})
    local bw=G_getW(bkgSp)
    local bh=G_getH(bkgSp)

    G_addWrapLb(bkgSp, ccp(20, 160), getlocal("ac_dbzb_tab3_desc", {rankProp.name}), G_getLS(22,20), 600, {anchorCcp=ccp(0,0.5)})
    local descLb=G_addLb(bkgSp, ccp(20, 115), getlocal("ac_dbzb_tab3_desc2"), G_getLS(20,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipOrange})
    G_addSp(bkgSp, ccp(G_getPx(descLb)+G_getW(descLb), G_getPy(descLb)), "IconGold.png", {anchorCcp=ccp(0,0.5), scale=1})
    G_addLb(bkgSp, ccp(G_getPx(descLb)+G_getW(descLb)+35, G_getPy(descLb)), cfg.showGem, 22, {anchorCcp=ccp(0,0.5)})

    local bx=540
    local maxLv=#cfg.giftRList
    local curLv=acDbzbVoApi:getCurLeve()
    local cNum=vo.p5-(curLv<1 and 0 or cfg.giftRList[curLv].value)
    local nextIdx=math.min(curLv+1, #cfg.giftRList)
    local nextNum=curLv<1 and cfg.giftRList[1].value or cfg.giftRList[nextIdx].value-cfg.giftRList[curLv].value

    local payIdx=G_isGermony() and cfg.chargeGEM or cfg.chargeCN
    local payStr=G_getMoneyName2(payIdx)
    local function payFun()
        local parStr=((zgmatchCfg.dbzb+payIdx-1).."_1")
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            local function callBack()
                G_closeAllCommonDialog()
            end

            socketHelper:jzpy_testPay(parStr, callBack)
            ----- 直购测试接口 --------
        else
            if payIdx>6 then
                G_gotoPay(payIdx,parStr,self.layerNum)
            else
                G_goZeroPay(payIdx,parStr,self.layerNum)
            end
            G_closeAllCommonDialog()
        end
    end
    if vo.gift[1]==0 then
        local vipSp=G_addSp(bkgSp, ccp(bx-10, G_getPy(descLb)-30), "vipPoint.png" , {anchorCcp=ccp(1, 0.5), scale=0.4})
        local addVipLb=G_addLb(bkgSp, ccp(bx, G_getPy(descLb)-30), G_isGermony() and cfg.vipPointGEM or cfg.vipPointCN, 22, {anchorCcp=ccp(0,0.5)})
        G_addBtn(bkgSp, self.layerNum, ccp(bx,10), payStr, "newUI_btn2.png", "newUI_btn2.png", payFun, {childNum=9, anchorCcp=ccp(0.5, 0)})
    else
        local btn=G_addBtn(bkgSp, self.layerNum, ccp(bx,10), getlocal("hasBuy"), "newUI_btn2.png", "newUI_btn2.png", payFun, {childNum=9, anchorCcp=ccp(0.5, 0)})
        btn:setEnabled(false)
    end

    AddProgramTimer(bkgSp, ccp(250, 45), 101, 102, "", "ac_dbzb_tab3_proBkg.png", "ac_dbzb_tab3_pro.png", 103)
    local timerSprite = tolua.cast(bkgSp:getChildByTag(101), "CCProgressTimer")
    timerSprite:setPercentage(cNum/nextNum*100)
    self.proSp=timerSprite
    self.lvLb=G_addLb(bkgSp, ccp(10, 45), G_LV()..curLv, 22, {anchorCcp=ccp(0,0.5)})
    self.proLb=G_addLb(bkgSp, ccp(250, 52), curLv<maxLv and cNum.."/"..nextNum or "", 20, {anchorCcp=ccp(0.5,0)})

    local function showGoToPanel()
        -- 获取途径
        local pid = "p5"
        local wayTb = acDbzbVoApi:getAcCfg().propList[pid].getActiveId
        local params = {closeCallBack = nil,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 570, height = 730, gotoFun=self.gotoFun, dataTb={acType="dbzb", wayTb=wayTb, noTouch=true}}
        G_acPropGetWaySD(params)
    end
    G_addScale9Sp(bkgSp, ccp(30, 15), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(150, 40), {anchorCcp=ccp(0,0.5)} )
    
    -- 排行榜道具数量
    local rd_rank = FormatItem(acDbzbVoApi:getAcCfg("rankProp"))[1]
    rd_rank.num = vo.p5
    G_addItem(bkgSp, self.layerNum, ccp(50, 15), 50, rd_rank, {anchorCcp=ccp(1,0.5), touchNum=2, isNoBg=true, childNum=1})
    local lb=G_addLb(bkgSp, ccp(50+5, 15), vo.p5, 20, {anchorCcp=ccp(0,0.5), childNum=2})
    
    G_addSp(bkgSp, ccp(50+100, 15), "newUI_plus1.png", {anchorCcp=ccp(0,0.5), scale=0.6, layerNum=self.layerNum+1, touchNum=3, callFun=showGoToPanel})
    self.hasLb=lb

    local titleSp=G_addSp(self.bgLayer, ccp(10, G_SH-390), "ac_dbzb_tab3_titleBkg.png", {anchorCcp=ccp(0,1)})
    G_addWrapLb(titleSp, ccp(2, G_getH(titleSp)*0.5), getlocal("ac_dbzb_tab3_box1"), G_getLS(22,20), G_getW(titleSp)-4, {anchorCcp=ccp(0,0.5), lbType="center"})

    local titleSp=G_addSp(self.bgLayer, ccp(G_SW-10, G_SH-390), "ac_dbzb_tab3_titleBk2.png", {anchorCcp=ccp(1,1)})
    G_addWrapLb(titleSp, ccp(2, G_getH(titleSp)*0.5), getlocal("ac_dbzb_tab3_box2"), G_getLS(22,20), G_getW(titleSp)-4, {anchorCcp=ccp(0,0.5), lbType="center"})

    local function rewardCallback( ... )
      local function rewardDialogCb()
        lockFun()
      end
      if G_checkClickEnable()==false then
          do
              return
          end 
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)
      require "luascript/script/game/scene/gamedialog/activityAndNote/acDbzbRewardDialog"
      local sd=acDbzbRewardDialog:new()
      local dialog= sd:init(self.layerNum+1,rewardDialogCb)
  end
  G_addSp(self.bgLayer, ccp(G_SW-260, G_SH-366), "newUI_box.png", {anchorCcp=ccp(0,0.5), layerNum=self.layerNum+1, touchNum=2, callFun=rewardCallback})
end

function acDbzbTab3:initTableView()
    self:initTop()
    local vo=acDbzbVoApi:getAcVo()
    local cfg=acDbzbVoApi:getAcCfg()

    self.len=#cfg.giftRList

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_SH-640),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,205))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv

    local function drawFun()
       local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acDbzbVoApi:updateData(sData.data.dbzb)
                FormatItem2(sData.data.dbzb.reward, true, true)
                self:updateUI()
            end
        end
        socketHelper:dbzb_treasureReward(callback)
    end
    local drawBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW*0.5, 15), getlocal("ac_ryml_lb23"), "newUI_btn8.png", "newUI_btn8.png", drawFun, {anchorCcp=ccp(0.5, 0)})
    drawBtn:setEnabled(acDbzbVoApi:canReward_tab3())
    self.drawBtn=drawBtn

    local curLv=acDbzbVoApi:getCurLeve()
    local showNum=math.ceil((G_SH-540)/95*0.5)
    local recordPoint = self.tv:getRecordPoint()
    local tvH=95*self.len
    if curLv<=showNum then
    elseif (self.len-curLv)<showNum then
        recordPoint.y=0
    else
        recordPoint.y=(G_SH-540)*0.5-(self.len-curLv)*95
    end
    self.tv:recoverToRecordPoint(recordPoint)
    self:updateFenLan()
end

function acDbzbTab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.len
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,95)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    self:initCell(cell, idx)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acDbzbTab3:initCell(cell, idx, isFenLan)
    local vo=acDbzbVoApi:getAcVo()
    local cfg=acDbzbVoApi:getAcCfg().giftRList[idx+1]
    local curLv=acDbzbVoApi:getCurLeve()
    local itemW=70
    local rdTb = FormatItem(cfg.r1, true, true)
    local leftBkgSp=G_addSp(cell, ccp(10, 95), "ac_dbzb_tab3_cellBkg.png", {anchorCcp=ccp(0,1)})
    local sx=G_getCenterSx(G_getW(leftBkgSp), itemW, #rdTb, 10)
    for k,v in pairs(rdTb) do
        sx=sx+(k-1)*(itemW+5)
        local icon=G_addItem(leftBkgSp, self.layerNum, ccp(sx, 10), itemW, v, {anchorCcp=ccp(0.5,0), touchNum=2, isShowNum=true})
        if v.type=="p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
        end

        if idx+1<=curLv and idx+1<=vo.gift[2] then
            G_addSp(leftBkgSp, ccp(sx, 0), "ac_dbzb_tab3_gou.png", {anchorCcp=ccp(0.5,0)})
        end
    end

    local rdTb = FormatItem(cfg.r2, true, true)
    local rightBkgSp=G_addSp(cell, ccp(G_SW-10, 95), "ac_dbzb_tab3_cellBkg2.png", {anchorCcp=ccp(1,1)})
    local sx=G_getCenterSx(G_getW(rightBkgSp), itemW, #rdTb, 10)
    for k,v in pairs(rdTb) do
        sx=sx+(k-1)*(itemW+5)
        local icon=G_addItem(rightBkgSp, self.layerNum, ccp(sx, 10), itemW, v, {anchorCcp=ccp(0.5,0), touchNum=2, isShowNum=true})
        if v.type=="p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
        end
        if vo.gift[1]==0 then
            local lockSp=G_addSp(icon, G_getC(icon), "ac_dbzb_tab3_lock.png", {anchorCcp=ccp(0.5,0.5)})
            lockSp:setScale(G_getW(icon)/G_getW(lockSp))
        elseif idx+1<=curLv and idx+1<=vo.gift[3] then
            G_addSp(rightBkgSp, ccp(sx, 0), "ac_dbzb_tab3_gou.png", {anchorCcp=ccp(0.5,0)})
        end
    end


    if idx+1<=curLv then
        G_addSp(cell, ccp(G_SW*0.5, 45), "ac_dbzb_tab3_numBkg.png", {anchorCcp=ccp(0.5,0.5)})
        if idx>0 then
            G_addSp(cell, ccp(G_SW*0.5, 45), "ac_dbzb_tab3_hPro.png", {anchorCcp=ccp(0.5,0), childNum=0})
        end
        if idx+1<curLv then
            G_addSp(cell, ccp(G_SW*0.5, 45), "ac_dbzb_tab3_hPro.png", {anchorCcp=ccp(0.5,1), childNum=0, scaleY=1.2})
        end
    else
        G_addSp(cell, ccp(G_SW*0.5, 45), "ac_dbzb_tab3_numBkg2.png", {anchorCcp=ccp(0.5,0.5)})
        G_addScale9Sp(leftBkgSp, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(leftBkgSp), G_getH(leftBkgSp)), {anchorCcp=ccp(0,0)} )
        G_addScale9Sp(rightBkgSp, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(rightBkgSp), G_getH(rightBkgSp)), {anchorCcp=ccp(0,0)} )
    end
    G_addLb(cell, ccp(G_SW*0.5, 45), idx+1, 25,{anchorCcp=ccp(0.5,0.5)})
end

function acDbzbTab3:updateUI()
    local vo = acDbzbVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)

            local cfg=acDbzbVoApi:getAcCfg()
            local curLv=acDbzbVoApi:getCurLeve()
            local cNum=vo.p5-(curLv<1 and 0 or cfg.giftRList[curLv].value)
            local nextIdx=math.min(curLv+1, #cfg.giftRList)
            local nextNum=curLv<1 and cfg.giftRList[1].value or cfg.giftRList[nextIdx].value-cfg.giftRList[curLv].value

            self.hasLb:setString("x"..vo.p5)
            self.lvLb:setString(G_LV()..curLv)
            self.proSp:setPercentage(cNum/nextNum*100)
            local maxLv=#cfg.giftRList
            if curLv<maxLv then
                self.proLb:setString(cNum.."/"..nextNum)
            else
                self.proLb:setString("")
            end
            self.drawBtn:setEnabled(acDbzbVoApi:canReward_tab3())
        end
        self:updateFenLan()
    end
end

function acDbzbTab3:dispose()
end

function acDbzbTab3:updateFenLan()
    local curLv=acDbzbVoApi:getCurLeve()
    if curLv and self.len and curLv<self.len then
        local index=math.min(self.len-1, math.max(4, math.ceil(curLv/5)*5-1))

        if self.fenLanBar then
            self.fenLanBar:removeFromParentAndCleanup(true)
            self.fenLanBar = nil
        end
        self.fenLanBar = G_addScale9Sp(self.bgLayer, ccp(0,100), "newUI_bkg6.png", CCRect(1, 1, 1, 1), CCSizeMake(G_SW, 100), {anchorCcp=ccp(0,0), opacity=0} )
        self:initCell(self.fenLanBar,index,true)
    end
end



