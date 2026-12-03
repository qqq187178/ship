acLighttowerTab2=commonDialog:new()

function acLighttowerTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acLighttowerTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    self:initTop()
    self:updateUI()
    return self.bgLayer
end
function acLighttowerTab2:updateUI()
    local function callFun()
        local acVo = acLighttowerVoApi:getAcVo()
        if acVo ~= nil then
            if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
              if self ~= nil then
                self:close()
              end
            elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
              local recordPoint = self.tv:getRecordPoint()
              self.tv:reloadData()
              self.tv:recoverToRecordPoint(recordPoint)
            end
            
            if self.payBtn1 then
                --充值领取状态 0未领取，1可领取 2已取
                local btnStr=""
                if acVo.shopInfo.c.r[1]==1 then
                    btnStr=getlocal("daily_scene_get")
                elseif acVo.shopInfo.c.r[1]==0 then
                    btnStr=getlocal("activity_heartOfIron_goto")
                else
                    btnStr=getlocal("activity_hadReward")
                end
                tolua.cast(self.payBtn1:getChildByTag(502),"CCLabelTTF"):setString(btnStr)
                if acVo.shopInfo.c.r[1]==2 then
                    self.payBtn1:setEnabled(false)
                else
                    self.payBtn1:setEnabled(true)
                end
            end
        end
    end
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.lighttower then
            acLighttowerVoApi:updata(sData.data.lighttower)
            callFun()
        end
    end
    socketHelper:getLighttowerShoplist(realSwitchSubTab)
end

function acLighttowerTab2:initTableView()
  local acVo=acLighttowerVoApi:getAcVo()
  local tNum=acVo.curSJ

  local tLb=GetTTFLabel(getlocal("ac_lighttower_tab2_tips"), G_getLS(20, 16))
  tLb:setAnchorPoint(ccp(0.5, 0))
  tLb:setPosition(ccp(G_VisibleSizeWidth*0.5, 30))
  tLb:setColor(ccc3(227, 139, 105))
  self.bgLayer:addChild(tLb)

  local function callBack(...)
    return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_SH-360-75),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(0, 75))
  self.tv:setMaxDisToBottomOrTop(120)
  self.bgLayer:addChild(self.tv)

end

function acLighttowerTab2:eventHandler(handler,fn,idx,cel)
  self.cellHeght = 130
  local acVo = acLighttowerVoApi:getAcVo()
  local shopData2=acVo.discount[acVo.todayNum]
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(shopData2)+1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60, idx == 0 and 155 or self.cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    if idx==0 then
        self:initTop2(cell)
        return cell
    end

    local backSprie=G_addScale9Sp(cell, ccp(G_SW/2, self.cellHeght-5), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW-20, 125), {anchorCcp=ccp(0.5,1), childNum=1})
    --折扣礼包（显示折扣，显示价格，限购数量，原价，奖励）
    local cfg=shopData2[idx]
    local zheNum=cfg[1]
    local curCostNum=cfg[2]
    local preCostNum=cfg[4]
    local hasCostNum=playerVoApi:getGems()
    local curBuyNum=acVo.shopInfo.p[idx]
    local maxBuyNum=cfg[3]
    local award = FormatItem(cfg[5])[1]
    local nameStr=award.name
    local descStr=award.desc

    local zheNum_de=zheNum
    if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="es" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="nl" then
        zheNum_de=zheNum*10
    end

    local hotIcon = G_addSp(backSprie, ccp(-5, G_getH(backSprie)+5), "acLighttower_zheBg.png", {anchorCcp=ccp(0, 1), childNum=10, noTouch=true})
    local hotLab=G_addLb(hotIcon, ccp(19, 42), getlocal("ac_rewardTask_tab2_zhe",{zheNum_de*10}), 18, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    hotLab:setRotation(-45)
    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fontSize = 18
    end
    local nameLb=G_addWrapLb(backSprie, ccp(115,G_getH(backSprie)-35),nameStr,G_getLS(20,16),340,{anchorCcp=ccp(0,0.5),lbType = "left",childNum = 1})
    nameLb:setColor(G_ColorGreen)

    -- 限购
    local btnX = G_getW(backSprie)-80
    local exchangeNum = maxBuyNum-curBuyNum
    if exchangeNum < 0 then
        exchangeNum = 0
    end
    local limitLb=G_addLb(backSprie, ccp(btnX, 22), getlocal("ac_tzjw_can_exchange",{exchangeNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    limitLb:setColor(ccc3(227,139,105))
    -- 奖励图标
    local icon,iconScale
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    icon,iconScale=G_getItemIcon(award,80,true,self.layerNum,checkTvScroll)
    -- end
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(58, 60)
    backSprie:addChild(icon)
    local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setTag(88)
    numLb:setPosition(icon:getContentSize().width-5,5)
    icon:addChild(numLb)

    -- 价格
    local lbY = 102
    local priceLb=GetTTFLabel(preCostNum, 18)
    priceLb:setAnchorPoint(ccp(0.5,0.5))
    priceLb:setColor(G_ColorRed)
    priceLb:setPosition(ccp(G_getW(backSprie)-130, lbY))
    backSprie:addChild(priceLb)

    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((priceLb:getContentSize().width+20) / line:getContentSize().width)
    line:setAnchorPoint(ccp(0.5,0.5))
    line:setPosition(getCenterPoint(priceLb))
    priceLb:addChild(line,2)

    local priceLb2=GetTTFLabel(curCostNum, 20)
    priceLb2:setAnchorPoint(ccp(0.5,0.5))
    priceLb2:setPosition(ccp(btnX, lbY))
    backSprie:addChild(priceLb2)

    local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    -- goldSp:setScale(0.3)
    goldSp:setAnchorPoint(ccp(0.5,0.5))
    goldSp:setPosition(ccp(G_getW(backSprie)-43, lbY))
    backSprie:addChild(goldSp)

    if hasCostNum<curCostNum then
      priceLb2:setColor(G_ColorRed)
    else
      priceLb2:setColor(G_ColorWhite)
    end

    local function onClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
        end

        local function duihuan()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.lighttower then
                    acLighttowerVoApi:updata(sData.data.lighttower)
                    self:updateUI()
                    
                    local award = FormatItem(sData.data.reward,true)
                    G_showRewardTip(award,true)

                    for k,v in pairs(award) do
                        G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                    end

                    local diffGems = playerVoApi:getGems()-curCostNum
                    playerVoApi:setValue("gems",diffGems)
                end
            end
            local function gotoPayHandler()
                G_closeAllCommonDialog()
                --去充值
                vipVoApi:showRechargeDialog(3)
            end
            local function buyHandler()
                socketHelper:getLighttowerShopping(tag,realSwitchSubTab)
            end
            if playerVoApi:getGems() < curCostNum then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoPayHandler,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1,nil,nil,gotoPayHandler,getlocal("confirm"),getlocal("activity_heartOfIron_goto"))
            else
                buyHandler()
            end
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),duihuan,getlocal("dialog_title_prompt"),getlocal("ac_lighttower_tab2_buy_tip",{curCostNum}),nil,self.layerNum+1)
    end
    local buyItem = G_addBtn(backSprie, self.layerNum, ccp(btnX, 62), getlocal("buy"), "newUI_btn6.png", "newUI_btn6.png", onClick, {anchorCcp=ccp(0.5, 0.5), tag=idx, scale=0.9, childNum=5, fsize=20/0.9, touchNum=2})

    if exchangeNum<1 or hasCostNum<curCostNum then
      buyItem:setEnabled(false)
    else
      buyItem:setEnabled(true)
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

function acLighttowerTab2:initTop()
    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fontSize = 18
    end
    local vo = acLighttowerVoApi:getAcVo()
    local shopData1=vo.recharge[vo.todayNum]

    local backSprie = G_addSp_noPlist(self.bgLayer,"public/acLightTower/acLighttower_banner.jpg",ccp(G_SW*0.5, G_SH-80),{anchorCcp=ccp(0.5,1), layerNum=self.layerNum, touchNum=5})
    if vo then
        -- 活动时间
        local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
        local fontSize = G_getLS(20, 18)
        local timeLb1 = G_addWrapLb(backSprie, ccp(G_getW(backSprie)/2, G_getH(backSprie)-98), getlocal("activity_timeLabel"), fontSize, G_SW - 20, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=G_subTitleColor, childNum=2})
        local timeLb2 = G_addWrapLb(backSprie, ccp(G_getW(backSprie)/2, G_getH(backSprie)-100), timeStr, fontSize, G_SW - 20, {anchorCcp=ccp(0.5, 1), lbType="center", childNum=2})
    end
    -- i
    G_addInfoBtn(backSprie, self.layerNum, ccp(G_getW(backSprie) - 40, G_getH(backSprie)-99), 6, "ac_lighttower_tab1_info", {childNum=3, labelCanScroll=true, anchorCcp=ccp(0.5, 0.5), touchNum=6, paramTb={{}, {}}})

    -- 奖励预览
    local function showAward()
        -- G_showReward5(self.layerNum+1, CCSizeMake(570, 400), "",shopData1[1][2],getlocal("activity_dlbz_ver4_see"), 4, {showProNum=true}) -- , topDesc=getlocal("ac_ddp_lp_title2")
        -- G_showReward(shopData1[1][2],self.layerNum,CCSizeMake(600,500),true,nil,"")

        local function confirm()
        end
        local ptb = {
            showProNum = true,
            okBtnStr = getlocal("confirm"),
            btnPicTb = {"newUI_btn5.png","newUI_btn5.png"},
            okFunc = confirm
        }

        G_showReward6(self.layerNum+1, CCSizeMake(570, 430), nil, shopData1[1][2], getlocal("super_weapon_challenge_reward_preview"), nil ,ptb)
    end
    local boxTouchSp=G_addScale9Sp(backSprie, ccp(15, 15), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(217, 165), {anchorCcp=ccp(0, 0), callFun=showAward, layerNum=self.layerNum, touchNum=6, opacity=0, childNum=1})

    -- 礼包标题
    local titleLb=G_addLb(backSprie, ccp(G_getW(backSprie)-45, 131), getlocal("ac_lighttower_tab2_pay1_title"), G_getLS(20, 18), {anchorCcp=ccp(1, 0.5), childNum=1})

    local desLb=G_addWrapLb(backSprie, ccp(280, 80),getlocal("ac_lighttower_tab2_pay1_desc"),G_getLS(20,16),350,{anchorCcp=ccp(0,0.5),lbType = "left",childNum = 1})

    local function rewardTiantang()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
        end
        if vo.shopInfo.c.r[1]==1 then
            --领奖
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.lighttower then
                    acLighttowerVoApi:updata(sData.data.lighttower)
                    self:updateUI()
                    local award = FormatItem(sData.data.reward,true)
                    G_showRewardTip(award,true)
                    for k,v in pairs(award) do
                        G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                    end
                end
            end
            socketHelper:getLighttowerDaycharge(1,realSwitchSubTab)
        elseif vo.shopInfo.c.r[1]==0 then
            G_closeAllCommonDialog()
            --去充值
            vipVoApi:showRechargeDialog(3)
        end
    end
    
    local rewardItem, menu, lb=G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-88, 30), getlocal("activity_heartOfIron_goto"), "acLighttower_go.png", "acLighttower_go.png", rewardTiantang, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=6, ftag=502})
    lb:setColor(ccc3(0, 0, 0))
    lb:setPositionY(34)
    self.payBtn1=rewardItem
end

function acLighttowerTab2:initTop2(cell)
    local cellH = 155
    local vo = acLighttowerVoApi:getAcVo()
    local shopData1=vo.recharge[vo.todayNum]
    local tkData=shopData1[2]
    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fontSize = 18
    end

    local backSprie=G_addScale9Sp(cell, ccp(G_SW/2, cellH - 5), "acLighttower_taskBg.png", CCRect(180, 40, 10, 5), CCSizeMake(G_SW-20, cellH-5), {anchorCcp=ccp(0.5,1), childNum=1})

    local titleLb=G_addLb(backSprie, ccp(20, G_getH(backSprie)-21), getlocal("ac_lighttower_tab2_tkTitle1",{vo.shopInfo.c.g,tkData[1]}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})

    local rewardItem=FormatItem(tkData[2],nil,true)
    local iconW = 80
    for k,v in pairs(rewardItem) do
        local icon = G_getItemIcon(v,iconW,true,self.layerNum+1,nil,self.tv,nil,nil,nil)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition((k-1)*90+60, 60)
        backSprie:addChild(icon)


        local numLabel=GetTTFLabel("x"..FormatNumber(v.num),22)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(icon:getContentSize().width-5, 5)
        numLabel:setScale(1/0.8)
        icon:addChild(numLabel,1)
    end

    local function rewardTiantang()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
        end
        if vo.shopInfo.c.r[2]==1 then
            --领奖
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.lighttower then
                    acLighttowerVoApi:updata(sData.data.lighttower)
                    self:updateUI()
                    local award = FormatItem(sData.data.reward,true)
                    G_showRewardTip(award,true)
                    for k,v in pairs(award) do
                        G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                    end
                end
            end
            socketHelper:getLighttowerDaycharge(2,realSwitchSubTab)
        elseif vo.shopInfo.c.r[2]==0 then
            G_closeAllCommonDialog()
            --去充值
            vipVoApi:showRechargeDialog(3)
        end
    end
    --充值领取状态 0未领取，1可领取 2已取
    local btnStr=""
    if vo.shopInfo.c.r[2]==1 then
        btnStr=getlocal("daily_scene_get")
    elseif vo.shopInfo.c.r[2]==0 then
        btnStr=getlocal("activity_heartOfIron_goto")
    else
        btnStr=getlocal("activity_hadReward")
    end
    local rewardItem=G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-85, 75), btnStr, "newUI_btn5.png", "newUI_btn5.png", rewardTiantang, {anchorCcp=ccp(0.5, 0.5), scale=0.9, childNum=5, fsize=20/0.9, touchNum=2})
    if vo.shopInfo.c.r[2]==2 then
        rewardItem:setEnabled(false)
    else
        rewardItem:setEnabled(true)
    end
    self.payBtn2=rewardItem
end

function acLighttowerTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end