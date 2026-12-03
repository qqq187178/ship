acAinltTab3=commonDialog:new()

function acAinltTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acAinltTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acAinltTab3:initTableView()
    local vo=acAinltVoApi:getAcVo()
    local sy=G_VisibleSizeHeight-326

    G_addSp(self.bgLayer, ccp(G_SW-120, sy), "ac_ainlt_item_icon.png" , {scale=0.38, anchorCcp=ccp(1,0.5)})
    self.jfLb=G_addLb(self.bgLayer, ccp(G_SW-120, sy), vo.jfNum, 20, {anchorCcp=ccp(0,0.5)})

    self.tvLen2=SizeOfTable(vo.acCfg.shopList)
    self.tvW2=180
    self.tvH2=250
    local function callBack2(...)
    return self:eventHandler2(...)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(G_VisibleSizeWidth-20,sy-60),nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(10,35)
    self.bgLayer:addChild(self.tv2)
    self.tv2:setMaxDisToBottomOrTop(120)
end

function acAinltTab3:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return math.ceil(self.tvLen2/3)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW2,self.tvH2)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local tw=G_VisibleSizeWidth-20
    local posTb={tw*0.2,tw*0.5,tw*0.8}
    for i=1,3 do
      local ixs=idx*3+i-1
      if ixs<self.tvLen2 then
      else
        return cell
      end

      local cellSp = LuaCCSprite:createWithSpriteFrameName("acjtzksd_bkg.png",function()end)
      cellSp:setAnchorPoint(ccp(0.5,0))
      -- cellSp:setOpacity(0)
      cellSp:setPosition(posTb[i],0)
      cell:addChild(cellSp)
      self:initCell(cellSp,ixs)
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

function acAinltTab3:initCell(cell,idx)
    local vo=acAinltVoApi:getAcVo()
    local cfg=vo.acCfg.shopList[idx+1]
    local itemInfo=FormatItem(cfg.r,true,true)[1]
    local bougthNum=vo.buyNumTb[idx+1] or 0
    local limitNum=cfg.limit
    local canBuyNum=limitNum-bougthNum
    local curPrice=cfg.cost

    local function touch(tag)
        print(tag)
        if self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
            print("buy...")

            local cfg=vo.acCfg.shopList[tag]

            local function sureFun(buyNum)
                print(buyNum)
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.ainlt then
                        acAinltVoApi:updateData(sData.data.ainlt)
                        FormatItem2(sData.data.ainlt.reward, true, true)
                        self:updateUI()

                        G_dadian2("acAinlt_ex_"..tag, buyNum)
                    end
                end
                socketHelper:ainlt_shop(tag, buyNum, realSwitchSubTab)
            end

            local td = acAinltExDialog:new()
            local costBuyNum=math.floor(vo.jfNum/cfg.cost)
            local maxNum=math.min(canBuyNum,costBuyNum)
            td:init(self.layerNum+1,sureFun,1,maxNum,cfg.cost,2)
        end
    end

    local icon, iconScale = G_getItemIcon(itemInfo, 80, true, self.layerNum)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(self.tvW2*0.5,self.tvH2-15)
    cell:addChild(icon,1)

    if itemInfo.type=="p" then
        G_showPropDetail2(itemInfo.key,icon,nil,nil,self.layerNum)
    end

    local picNumsStr = GetTTFLabel("x"..itemInfo.num,25)
    picNumsStr:setAnchorPoint(ccp(0,0))
    picNumsStr:setPosition(ccp(icon:getPositionX()-35,icon:getPositionY()-80))
    cell:addChild(picNumsStr,2)

    local sy=160
    local lastNumLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{canBuyNum,limitNum}),25)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(self.tvW2*0.5,sy-25)
    cell:addChild(lastNumLb)
    
    local goldIcon = CCSprite:createWithSpriteFrameName("ac_ainlt_item_icon.png")
    goldIcon:setScale(0.35)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(icon:getPositionX()-60,sy-75)
    cell:addChild(goldIcon,1)

    local costLb = GetTTFLabel(curPrice,25)
    costLb:setAnchorPoint(ccp(0,0.5))
    costLb:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY())
    cell:addChild(costLb,1)

    local btnItem1=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",touch,idx+1,getlocal("buy"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    -- btnItem1:setScale(0.8)
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(self.tvW2*0.5,8))
    cell:addChild(btn1)

    if vo.jfNum<curPrice then
        costLb:setColor(G_ColorRed)
        btnItem1:setEnabled(false)
    end
end

function acAinltTab3:updateUI()
    local vo = acAinltVoApi:getAcVo()
    if vo ~= nil then
        local recordPoint2 = self.tv2:getRecordPoint()
        self.tv2:reloadData()
        self.tv2:recoverToRecordPoint(recordPoint2)

        self.jfLb:setString(vo.jfNum)
    end
end

function acAinltTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
