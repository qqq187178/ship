acQshyTab3=commonDialog:new()

function acQshyTab3:new(goFun)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.goFun=goFun
    return nc
end 

function acQshyTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acQshyTab3:initTableView()
    local vo=acQshyVoApi:getAcVo()
    -- top
    local isEnd=false
    local cfgIdx=vo.cr+1
    local tcfg=vo.acCfg.rewardList[cfgIdx]
    local nextNeedNum
    local tstr="ac_qshy_lb3"
    if tcfg==nil then
        isEnd=true
        tcfg=vo.acCfg.rewardList[vo.cr]
        nextNeedNum=tcfg.needFloor
        tstr="ac_qshy_lb15"
    else
        nextNeedNum=tcfg.needFloor
    end
    local wcNum=vo.qsNum
    local curNeedNum=tcfg.needFloor
    local topBkg=G_addScale9Sp(self.bgLayer, ccp(10, G_SH-180), "ac_common_infoBkg1.png", CCRect(10,10,1,1), CCSizeMake(G_SW-20, 160), {anchorCcp=ccp(0,1)} )
    local tw=G_getW(topBkg)
    local th=G_getH(topBkg)
    -- G_addSp(topBkg, ccp(10,th*0.5), "blueBg.png" , {scale=0.8, anchorCcp=ccp(0,0.5)})
    local costItem=FormatItem(tcfg.r)[1]
    local icon,scale,itemNumLb=G_addItem(topBkg, self.layerNum, ccp(15,th*0.5), 80, costItem, {anchorCcp=ccp(0,0.5), touchNum=5, isShowNum=true})
    self.itemNumLb=itemNumLb

    self.lb=G_addWrapLb(topBkg, ccp(110, th*0.5), getlocal(tstr,{wcNum, curNeedNum, nextNeedNum}), G_getLS(20,16), 350, {anchorCcp=ccp(0,0.5)})
    local function drawFun()
        local function buyCallBack(fn, data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                acQshyVoApi:updateData(sData.data.qshy) 
                FormatItem2(sData.data.qshy.reward, true, true)
                self:updateUI()
            end
        end
        socketHelper:qshy_get(buyCallBack)
    end
    local function gotoFun()
        self.goFun()
    end
    self.btn1=G_addBtn(topBkg, self.layerNum, ccp(tw-20, 35), getlocal("daily_scene_get"), "dailyTask3_btn.png","dailyTask3_btnDown.png", drawFun, {touchNum=5, anchorCcp=ccp(1,0)})
    self.btn2=G_addBtn(topBkg, self.layerNum, ccp(tw-20, 35), getlocal("activity_heartOfIron_goto"), "dailyTask3_btn.png","dailyTask3_btnDown.png", gotoFun, {touchNum=5, anchorCcp=ccp(1,0)})
    
    if wcNum>=curNeedNum then
        self.btn1:setVisible(true)
        self.btn2:setVisible(false)
    else
        self.btn1:setVisible(false)
        self.btn2:setVisible(true)
    end

    if isEnd==true then
        self.btn1:setVisible(false)
        self.btn2:setVisible(false)
    end

    -- mid
    local midx=G_SW*0.5
    local midy=G_SH-380
    G_addSp(self.bgLayer, ccp(midx,midy), "qshy_p2.png" , {scale=0.4, anchorCcp=ccp(1,0.5)})
    self.hasLb=G_addLb(self.bgLayer, ccp(midx+5, midy), vo.jzNum, 22, {anchorCcp=ccp(0,0.5)})

    -- tv
    local sy=G_SH-430
    self.tvW=180
    self.tvH=250
    self.tvLen=SizeOfTable(acQshyVoApi:getList())
    local cellH=self.tvH
    local len=math.ceil(self.tvLen/3)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    -- G_addScale9Sp(self.bgLayer, ccp(10, 20), "acXrqd_kuang.png", CCRect(5,6,1,1), CCSizeMake(G_VisibleSizeWidth-20, sy-20+10) )
    self.tv = G_addTv(self.bgLayer, ccp(0,20), self.layerNum, CCSizeMake(G_VisibleSizeWidth, sy), callFun, callFun2, cellH, len)
end

function acQshyTab3:tvHandler(cell,idx,cellH)
    local tw=G_VisibleSizeWidth-20
    local posTb={tw*0.19,tw*0.52,tw*0.85}
    for i=1,3 do
      local ixs=idx*3+i-1
      if ixs<self.tvLen then
      else
        return cell
      end

      local cellSp = LuaCCSprite:createWithSpriteFrameName("acNszb_itemBg.png",function()end)
      cellSp:setAnchorPoint(ccp(0.5,1))
      cellSp:setPosition(posTb[i],self.tvH)
      cell:addChild(cellSp)
      self:initCell(cellSp,ixs)
    end
end

function acQshyTab3:initCell(cell,idx)
    local vo=acQshyVoApi:getAcVo()
    local allCfg=acQshyVoApi:getList()[idx+1]
    local cfg=allCfg.cfg
    local info=allCfg.info
    local itemInfo=FormatItem(cfg.r,true,true)[1]
    local buyNum=allCfg.buyNum
    local qsNum=vo.qsNum
    local maxBuyNum=math.min(cfg.limit-buyNum, math.floor(vo.jzNum/cfg.cost))

    local bgW,bgH = G_getW(cell), G_getH(cell)

    local function checkTvScroll()
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            return true
        else
            return false
        end
    end

    local function touch(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local buyItem = FormatItem(cfg.r)[1]
            local function sureToBuy(buyNum2)
                local function buyCallBack(fn, data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data then
                        acQshyVoApi:updateData(sData.data.qshy) 
                        FormatItem2(sData.data.qshy.reward, true, true)
                        self:updateUI()
                        G_dadian2("ac_qshy_dui"..tag, buyNum2)
                    end
                end
                socketHelper:qshy_shop(tag, buyNum2, buyCallBack)
            end
            local costTb = {}
            costTb["qshy"] = cfg.cost
            smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1,buyItem,costTb,sureToBuy,maxBuyNum)
        end
    end

    local icon, iconScale = G_getItemIcon(itemInfo, 80, true, self.layerNum, checkTvScroll)
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(ccp(bgW * 0.5,bgH - 80 * 0.5 - 10))
    cell:addChild(icon,1)

    local numLb=GetTTFLabel("x"..FormatNumber(itemInfo.num),25/iconScale)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setTag(88)
    numLb:setPosition(icon:getContentSize().width-5,5)
    icon:addChild(numLb)

    if itemInfo.type=="p" then
        G_showPropDetail2(itemInfo.key, icon, nil, nil, self.layerNum, 88)
    end

    local sy=160
    local lastNumLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{buyNum, cfg.limit}),25)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(bgW*0.5,sy-30)
    cell:addChild(lastNumLb)
    if buyNum>=cfg.limit then
        lastNumLb:setColor(G_ColorRed)
    end

    local goldIcon = CCSprite:createWithSpriteFrameName("qshy_p2.png")
    goldIcon:setScale(0.4)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(icon:getPositionX()-35,sy-68)
    cell:addChild(goldIcon,1)

    local costStr2 = GetTTFLabel(cfg.cost,22)
    costStr2:setAnchorPoint(ccp(0,0.5))
    costStr2:setPosition(goldIcon:getPositionX()+40,goldIcon:getPositionY())
    cell:addChild(costStr2,1)
    if maxBuyNum<1 then
        costStr2:setColor(G_ColorRed)
    end

    local btnItem1=GetButtonItem("acNszb_btn.png","acNszb_btnDown.png","acNszb_btnDown.png",touch,cfg.index,getlocal("buy"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(bgW * 0.5,32))
    cell:addChild(btn1)

    if qsNum<cfg.needFloor then
        btnItem1:setEnabled(false)
        local maskSp=G_addScale9Sp(cell, ccp(0, 0), "BlackAlphaBg.png", CCRect(1, 1, 1, 1), CCSizeMake(G_getW(cell), G_getH(cell)), {anchorCcp=ccp(0,0), childNum=10, layerNum=self.layerNum, touchNum=2} )
        G_addWrapLb(maskSp, ccp(G_getW(maskSp)*0.5, 20), getlocal("ac_qshy_lb2",{cfg.needFloor}), G_getLS(20,16), G_getW(cell)-10, {fColor=G_ColorRed, anchorCcp=ccp(0.5,0), lbType="center"})
    elseif maxBuyNum<1 then
        btnItem1:setEnabled(false)
    end
end

function acQshyTab3:updateUI()
    local vo=acQshyVoApi:getAcVo()
    if self and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    if self and self.hasLb then
        self.hasLb:setString(vo.jzNum)
    end

    if self.lb then
        local isEnd=false
        local tcfg=vo.acCfg.rewardList[vo.cr+1]
        local wcNum=vo.qsNum
        local nextNeedNum
        local tstr="ac_qshy_lb3"
        if tcfg==nil then
            isEnd=true
            tcfg=vo.acCfg.rewardList[vo.cr]
            nextNeedNum=tcfg.needFloor
            tstr="ac_qshy_lb15"
        else
            nextNeedNum=tcfg.needFloor
        end
        local curNeedNum=tcfg.needFloor
        self.lb:setString(getlocal(tstr,{wcNum, curNeedNum, nextNeedNum}))

        local costItem=FormatItem(tcfg.r)[1]
        self.itemNumLb:setString("x"..costItem.num)

        if wcNum>=curNeedNum then
            self.btn1:setVisible(true)
            self.btn2:setVisible(false)
        else
            self.btn1:setVisible(false)
            self.btn2:setVisible(true)
        end

        if isEnd==true then
            self.btn1:setVisible(false)
            self.btn2:setVisible(false)
        end
    end
end

function acQshyTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.gotoFun=nil
end
