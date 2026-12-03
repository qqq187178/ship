acXrqdTab3=commonDialog:new()

function acXrqdTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acXrqdTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acXrqdTab3:initTableView()
    local vo=acXrqdVoApi:getAcVo()
    local cfg=vo.acCfg

    local bkg = G_addGroup_acTop(self.bgLayer, "xrqd_tab3", self.layerNum, 2, vo.st, vo.et-24*3600, 1)

    local sy = bkg:getPositionY()-bkg:getContentSize().height-32
    local rd = FormatItem( {xrqd={{xrqd_a3=1,index=1}}}, true ,true)[1]
    local sp1 = G_addItem(self.bgLayer, self.layerNum, ccp(30,sy), 50, rd, {isNoBg=true})
    self.lb1 = G_addLb(self.bgLayer, ccp(sp1:getPositionX()+sp1:getContentSize().width*0.5,sp1:getPositionY()), vo.xrqd_a3, 22)

    local rd2 = FormatItem( {xrqd={{xrqd_a4=1,index=1}}}, true ,true)[1]
    local sp2 = G_addItem(self.bgLayer, self.layerNum, ccp(G_getLS(180,160),sy), 65, rd2, {isNoBg=true})
    local num2 = vo.score[1]+vo.score[2]+vo.score[3]+vo.score[4]
    local numStr2 = getlocal("ac_xrqd_lab22", {num2})
    self.lb2 = G_addLb(self.bgLayer, ccp(sp2:getPositionX()+sp2:getContentSize().width*0.65,sp2:getPositionY()), numStr2, G_getLS(22,16))

    local rd3 = FormatItem( {xrqd={{xrqd_a5=1,index=1}}}, true ,true)[1]
    local sp3 = G_addItem(self.bgLayer, self.layerNum, ccp(400,sy), 65, rd2, {isNoBg=true})
    local numStr3 = getlocal("ac_xrqd_lab23", {vo.tscore})
    self.lb3 = G_addLb(self.bgLayer, ccp(sp3:getPositionX()+sp3:getContentSize().width*0.65,sp3:getPositionY()), numStr3, G_getLS(22,16))

    sy = sy - 40
    self.tvW=180
    self.tvH=250
    self.tvLen = SizeOfTable(cfg.shopList)
    local cellH=self.tvH
    local len=math.ceil(self.tvLen/3)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    G_addScale9Sp(self.bgLayer, ccp(10, 20), "acXrqd_kuang.png", CCRect(5,6,1,1), CCSizeMake(G_VisibleSizeWidth-20, sy-20+10) )
    self.tv = G_addTv(self.bgLayer, ccp(0,25), self.layerNum, CCSizeMake(G_VisibleSizeWidth, sy-20), callFun, callFun2, cellH, len)


end

function acXrqdTab3:tvHandler(cell,idx,cellH)
    local tw=G_VisibleSizeWidth-20
    local posTb={tw*0.2,tw*0.52,tw*0.84}
    for i=1,3 do
      local ixs=idx*3+i-1
      if ixs<self.tvLen then
      else
        return cell
      end

      local cellSp = LuaCCSprite:createWithSpriteFrameName("acXrqd_shop_bkg.jpg",function()end)
      cellSp:setAnchorPoint(ccp(0.5,1))
      cellSp:setPosition(posTb[i],self.tvH)
      cell:addChild(cellSp)
      self:initCell(cellSp,ixs)
    end

end

function acXrqdTab3:initCell(cell,idx)
    local vo=acXrqdVoApi:getAcVo()
    local cfg=vo.acCfg.shopList[idx+1]
    local itemInfo=FormatItem(cfg.r,true,true)[1]
    local lastNum=cfg.limit-vo.shop[idx+1]

    local function touch(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.xrqd then
                    acXrqdVoApi:updateData(sData.data.xrqd) 
                    FormatItem2(sData.data.xrqd.reward, true ,true)
                    self:updateUI()
                end
            end
            socketHelper:xrqd_exchange(tag,1,realSwitchSubTab)
        end
    end

    local icon, iconScale = G_getItemIcon(itemInfo, 80, true, self.layerNum)
    icon:setAnchorPoint(ccp(0.5,0))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(self.tvW*0.5,100)
    cell:addChild(icon)

    local picNumsStr = GetTTFLabel("x"..itemInfo.num,25)
    picNumsStr:setAnchorPoint(ccp(1,0))
    picNumsStr:setPosition(icon:getPositionX()+40,icon:getPositionY()+5)
    cell:addChild(picNumsStr)
    
    local goldIcon = CCSprite:createWithSpriteFrameName("acXrqd_item3.png")
    goldIcon:setScale(0.5)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(icon:getPositionX()-65,75)
    cell:addChild(goldIcon,1)

    local costStr = GetTTFLabelWrap(cfg.coinCost,25,CCSizeMake(70,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    costStr:setAnchorPoint(ccp(0,0.5))
    costStr:setPosition(goldIcon:getPositionX()+45,goldIcon:getPositionY())
    cell:addChild(costStr,1)

    local btnItem1=GetButtonItem("acPdd_btn1.png","acPdd_btn2.png","acPdd_btn2.png",touch,idx+1,getlocal("buy"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(self.tvW*0.5,8))
    cell:addChild(btn1)

    local lbBkg = CCSprite:createWithSpriteFrameName("acXrqd_lb_bkg.png")
    lbBkg:setAnchorPoint(ccp(0.5,1))
    lbBkg:setPosition(self.tvW*0.5, self.tvH-10)
    cell:addChild(lbBkg)

    local tipStr=getlocal("ac_xrqd_lab9",{lastNum})
    local numStr=lastNum
    local isMask=false
    if cfg.limitType==1 and vo.tscore<cfg.num then
        tipStr=getlocal("ac_xrqd_lab11")
        numStr=cfg.num
        btnItem1:setEnabled(false)
        isMask=true
    elseif cfg.limitType==2 and vo.score[1]+vo.score[2]+vo.score[3]+vo.score[4]<cfg.num then
        tipStr=getlocal("ac_xrqd_lab12")
        numStr=cfg.num
        btnItem1:setEnabled(false)
        isMask=true
    elseif cfg.limitType==3 and (vo.maxrank==0 or vo.maxrank>cfg.num or acXrqdVoApi:isOver()==false) then
        tipStr=getlocal("ac_xrqd_lab13")
        numStr=cfg.num
        btnItem1:setEnabled(false)
        isMask=true
    end

    if lastNum<1 then
        btnItem1:setEnabled(false)
    end

    local tipLb = GetTTFLabel(tipStr,G_getLS(22,14))
    tipLb:setAnchorPoint(ccp(0.5,0.5))
    tipLb:setPosition(self.tvW*0.5,self.tvH-25)
    cell:addChild(tipLb,2)

    local tipNum = GetTTFLabel(numStr,22)
    tipNum:setAnchorPoint(ccp(0.5,0.5))
    tipNum:setPosition(self.tvW*0.5,self.tvH-50)
    cell:addChild(tipNum,2)

    if isMask==true then
        local masksp = G_addScale9Sp(cell, ccp(0, 0), "BlackAlphaBg.png", CCRect(10, 10,1,1), CCSizeMake(cell:getContentSize().width,cell:getContentSize().height) )
        masksp:setOpacity(200)
    end
end

function acXrqdTab3:updateUI()
    local vo = acXrqdVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)

            self.lb1:setString(vo.xrqd_a3)

            local num2 = vo.score[1]+vo.score[2]+vo.score[3]+vo.score[4]
            local numStr2 = getlocal("ac_xrqd_lab22", {num2})
            self.lb2:setString(numStr2)

            local numStr3 = getlocal("ac_xrqd_lab23", {vo.tscore})
            self.lb3:setString(numStr3)
        end
    end
end

function acXrqdTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
