acPjzzDialog=commonDialog:new()

function acPjzzDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.isToday = nil
    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acPjzzDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.pjzz then
            acPjzzVoApi:updateData(sData.data.pjzz)
            
            self.isToday = acPjzzVoApi:isToday()
            self:initTitle()
        end
    end
    socketHelper:pjzz_refresh(realSwitchSubTab)
end

function acPjzzDialog:initTitle()
    local vo=acPjzzVoApi:getAcVo()
    local cfg=vo.acCfg

    local sy=G_VisibleSizeHeight-85
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acpjzzBkg.jpg", ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5,1)})
    local pstr1=(cfg.discount[1]-cfg.discount[2])*100
    local pstr2=cfg.discount[#cfg.discount]*100
    bkg:setScaleX(1.005)
    if vo.version > 5 then
        G_addLabelView(bkg, self.layerNum, ccp(20,bkg:getContentSize().height-115), CCSizeMake(220,100), getlocal("ac_pjzz_desc_c6",{pstr1,pstr2}), {fColor=G_ColorYellowPro})
    else
        G_addLabelView(bkg, self.layerNum, ccp(20,bkg:getContentSize().height-115), CCSizeMake(220,100), getlocal("ac_pjzz_desc",{pstr1,pstr2}), {fColor=G_ColorYellowPro})
    end
    G_addAcTime(bkg, vo.st, vo.et, ccp(10,30), {type=3, fsize=22, fColor=G_textColor})

    sy=sy-bkg:getContentSize().height-80

    local leftBkg = G_addScale9Sp(self.bgLayer, ccp(0,sy-10), "acpjzz_bkg1.png", CCRect(60,76,1,1), CCSizeMake(G_getLS(220,260), 76))
    local midx=leftBkg:getContentSize().width-80
    local midy=leftBkg:getContentSize().height-35
    G_addLb(leftBkg, ccp(midx,midy), getlocal("ac_pjzz_lb3"), G_getLS(22,16), {anchorCcp=ccp(1,0)})
    self.zheLb=G_addLb(leftBkg, ccp(midx+45,midy+3), "-"..(100-vo.zheNum*100).."%", 20, {anchorCcp=ccp(0.5,0), fColor=G_ColorRed})

    local rd1={p={}}
    local tlb1=getlocal("ac_pjzz_lb1")
    local rd2={p={}}
    local tlb2=getlocal("ac_pjzz_lb2")
    if vo.version > 5 then
        rd1 = cfg.showP1
        rd2 = cfg.showP2
    else
        for k,v in pairs(cfg.p1) do
            local xx=G_clone(v.r.p)
            xx.index=k
            table.insert(rd1.p,xx)
        end
        for k,v in pairs(cfg.p2) do
            local xx=G_clone(v.r.p)
            xx.index=k
            table.insert(rd2.p,xx)
        end
    end

    local titleTb={tlb1, tlb2}
    local rdTb={rd1, rd2}
    G_addGroup_showRewardBtn(self.bgLayer, ccp(G_VisibleSizeWidth-30, sy+20), titleTb, rdTb, {layerNum=self.layerNum, btnPic="ac_ryml_btn1.png", anchorCcp=ccp(1,0), type=2,size=CCSizeMake(600, 800)})

    sy=sy-30
    self.tvW=180
    self.tvH=250
    self.tvLen=SizeOfTable(vo.shopList)
    local cellH=self.tvH
    local len=math.ceil(self.tvLen/3)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    -- G_addScale9Sp(self.bgLayer, ccp(10, 20), "acXrqd_kuang.png", CCRect(5,6,1,1), CCSizeMake(G_VisibleSizeWidth-20, sy-20+10) )
    self.tv = G_addTv(self.bgLayer, ccp(0,120), nil, CCSizeMake(G_VisibleSizeWidth, sy-80-G_is5x(50,0)), callFun, callFun2, cellH, len)


    local addBtnY=G_is5x(30,0)
    local function lockFun()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.pjzz then
                playerVoApi:setGems(playerVoApi:getGems()-vo.costNum)

                if vo.costNum==0 then
                    G_dadian2("ac_pjzz_reset_free",1)
                else
                    G_dadian2("ac_pjzz_reset",1)
                end

                acPjzzVoApi:updateData(sData.data.pjzz)
                
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jhsr_lb7"),30)
                self:updateUI()
            end
        end
        
        local function callFun()
            socketHelper:pjzz_reset(realSwitchSubTab)
        end
        if vo.costNum==0 then
            callFun()
        else
            G_checkGem(vo.costNum,getlocal("championshipWar_second_tip_des",{vo.costNum}),self.layerNum,callFun)
        end
    end
    local lockBtn=GetButtonItem("accm_btn3.png","accm_btn4.png","accm_btn3.png",lockFun,2,getlocal("dailyTaskFlush"),G_getLS(25,22))
    lockBtn:setAnchorPoint(ccp(0.5,0))
    local lockMenu=CCMenu:createWithItem(lockBtn)
    lockMenu:setPosition(G_VisibleSizeWidth*0.5,30+addBtnY)
    lockMenu:setTouchPriority(-(self.layerNum-1)*20-4);
    self.bgLayer:addChild(lockMenu)

    self.costSp = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,105+addBtnY), "IconGold.png", {anchorCcp=ccp(1,0.5)})
    if vo.costNum==0 then
        self.costSp:setVisible(false)
        self.costLb = G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,105+addBtnY), getlocal("daily_lotto_tip_2"), 22, {anchorCcp=ccp(0.5,0.5)})
    else
        self.costSp:setVisible(true)
        self.costLb = G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,105+addBtnY), vo.costNum, 22, {anchorCcp=ccp(0,0.5)})
    end


    local function callback()
        self:recordHandler()
    end

    local heroInfoItem = GetButtonItem("ac_common_log2.png","ac_common_log2.png","ac_common_log2.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(1,0))
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(G_VisibleSizeWidth-50,60+addBtnY))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_happyday_log"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lastLb2:setAnchorPoint(ccp(0.5,1))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()-heroInfoItem:getContentSize().width*0.5+5,heroMenu:getPositionY()))
    self.bgLayer:addChild(lastLb2)

end

function acPjzzDialog:tick()
    if acPjzzVoApi:acIsStop() == true then
        self:close()
        do return end
    end

    local istoday = acPjzzVoApi:isToday()
    if istoday ~= self.isToday then
        if self then
            self.isToday = istoday
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.pjzz then
                    acPjzzVoApi:updateData(sData.data.pjzz)
                    
                    self:updateUI()
                end
            end
            socketHelper:pjzz_refresh(realSwitchSubTab)
        end
    end
end

function acPjzzDialog:tvHandler(cell,idx,cellH)
    local tw=G_VisibleSizeWidth-20
    local posTb={tw*0.2,tw*0.52,tw*0.84}
    for i=1,3 do
      local ixs=idx*3+i-1
      if ixs<self.tvLen then
      else
        return cell
      end

      local vo=acPjzzVoApi:getAcVo()
      local cfg=vo.shopList[ixs+1]
      local bkgStr = cfg.isGood==true and "acpjzz_item_bkg.png" or "acjtzksd_bkg.png"
      local cellSp = LuaCCSprite:createWithSpriteFrameName(bkgStr,function()end)
      cellSp:setAnchorPoint(ccp(0.5,1))
      cellSp:setPosition(posTb[i],self.tvH)
      cell:addChild(cellSp)
      self:initCell(cellSp,ixs)
    end
end

function acPjzzDialog:initCell(cell,idx)
    local vo=acPjzzVoApi:getAcVo()
    local cfg=vo.shopList[idx+1]
    local itemInfo=FormatItem(cfg.r,true,true)[1]
    local canBuyNum=1-vo.slog[idx+1]
    local zheNum=vo.zheNum
    local curPrice=math.floor(cfg.price*zheNum)

    for k1,v1 in pairs(vo.blog) do
        if v1==idx+1 then
            zheNum=vo.acCfg.discount[k1]
            curPrice=math.floor(cfg.price*zheNum)
        end
    end

    local function touch(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.pjzz then
                    acPjzzVoApi:updateData(sData.data.pjzz)

                    local cfg=vo.shopList[tag]
                    if cfg.isGood then
                        G_dadian2("ac_pjzz_reset_1",1)
                    else
                        G_dadian2("ac_pjzz_reset_2",1)
                    end

                    playerVoApi:setGems(playerVoApi:getGems()-curPrice)
                    
                    FormatItem2(sData.data.pjzz.reward, true, true)
                    self:updateUI()
                end
            end
            local function callFun()
                socketHelper:pjzz_shop(tag, curPrice, realSwitchSubTab)
            end
            G_checkGem(curPrice,getlocal("ac_jhxg_lb4",{curPrice}),self.layerNum,callFun)
        end
    end

    local icon, iconScale = G_getItemIcon(itemInfo, 80, true, self.layerNum)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(self.tvW*0.5,self.tvH-15)
    cell:addChild(icon,1)

    local picNumsStr = GetTTFLabel("x"..itemInfo.num,25)
    picNumsStr:setAnchorPoint(ccp(1,0))
    picNumsStr:setPosition(ccp(icon:getPositionX()+40,icon:getPositionY()-80))
    cell:addChild(picNumsStr,2)

    local sy=160
    local lastNumLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{canBuyNum,1}),25)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(self.tvW*0.5,sy-25)
    cell:addChild(lastNumLb)

    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setScale(1.2)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(icon:getPositionX()-60,sy-75)
    cell:addChild(goldIcon,1)
    
    if zheNum<1 then
        local costStr = GetTTFLabel(cfg.price,25)
        costStr:setAnchorPoint(ccp(0,0.5))
        costStr:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY()+15)
        cell:addChild(costStr,1)
        costStr:setColor(G_ColorRed)

        local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
        rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
        rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
        rline:setAnchorPoint(ccp(0,0.5))
        cell:addChild(rline)
    end

    local costStr2 = GetTTFLabel(curPrice,22)
    costStr2:setAnchorPoint(ccp(0,0.5))
    costStr2:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY()-10)
    cell:addChild(costStr2,1)
    costStr2:setColor(G_ColorGreen)

    if zheNum==1 then
        costStr2:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY())
    end

    local btnItem1=GetButtonItem("acPdd_btn1.png","acPdd_btn2.png","acPdd_btn2.png",touch,idx+1,getlocal("buy"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    -- btnItem1:setScale(0.8)
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(self.tvW*0.5,8))
    cell:addChild(btn1)

    if canBuyNum<1 then
      btnItem1:setEnabled(false)
    end

    if zheNum<1 then
        local sellIcon = CCSprite:createWithSpriteFrameName("ac_double112018_zhe.png")
        sellIcon:setPosition(0,self.tvH-8)
        sellIcon:ignoreAnchorPointForPosition(false)
        sellIcon:setAnchorPoint(ccp(0,1))
        cell:addChild(sellIcon,10)

        local saleNumStr = GetTTFLabel("-"..(100-zheNum*100).."%",25)
        saleNumStr:setAnchorPoint(ccp(0.5,0.5))
        saleNumStr:setPosition(sellIcon:getContentSize().width-50,sellIcon:getContentSize().height-25)
        saleNumStr:setRotation(-45)
        sellIcon:addChild(saleNumStr)
    end

    if canBuyNum<1 then
        local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("acpjzz_mask.png",CCRect(1, 1, 1, 1),function()end)
        local size=CCSizeMake(cell:getContentSize().width,cell:getContentSize().height)
        maskSp:setContentSize(size)
        maskSp:setAnchorPoint(ccp(0,0))
        maskSp:setPosition(0,0)
        maskSp:setTouchPriority(-(self.layerNum-1)*20-5)
        cell:addChild(maskSp,10)

        local tipLb = GetTTFLabel(getlocal("ac_pjzz_lb4"),G_getLS(30,20))
        tipLb:setAnchorPoint(ccp(0.5,0.5))
        tipLb:setPosition(maskSp:getContentSize().width*0.5,maskSp:getContentSize().height*0.5)
        tipLb:setColor(G_ColorRed)
        maskSp:addChild(tipLb)
    end
end

function acPjzzDialog:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report ==nil or #sData.data.report ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                    desc=getlocal("ac_pjzz_lb5",{v[3]})
                  local reward={}
                  local rdTb=FormatItem2(v[2])
                  for m,n in pairs(rdTb) do
                      table.insert(reward,n)
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("ac_Gqlh_log"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:pjzz_getReportLog(callback)
end

function acPjzzDialog:updateUI()
    local vo = acPjzzVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        self.zheLb:setString("-"..(100-vo.zheNum*100).."%")
        if vo.costNum==0 then
            self.costSp:setVisible(false)
            self.costLb:setString(getlocal("daily_lotto_tip_2"))
        else
            self.costSp:setVisible(true)
            self.costLb:setString(vo.costNum)
        end
    end
end

function acPjzzDialog:dispose()
    
end
