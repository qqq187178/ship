-- 王者之争 王者之证（战令）第3页 提升等级
kingBattleOrderDialogTab3=commonDialog:new()

function kingBattleOrderDialogTab3:new(topSp)
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.topSp = topSp
    return nc
end

function kingBattleOrderDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function kingBattleOrderDialogTab3:initTableView()

    local tipLb=GetTTFLabelWrap(getlocal("ac_ryml_buyExp_tip"),G_getLS(20,18),CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    tipLb:setAnchorPoint(ccp(0.5,0))
    tipLb:setPosition(ccp(G_VisibleSizeWidth*0.5,30))
    self.bgLayer:addChild(tipLb)
    tipLb:setColor(G_tabTitleColorSelected)

    local tvY = tipLb:getPositionY() + tipLb:getContentSize().height + 4
    local vo=kingBattleVoApi:getAcVo()
    self.tvLen=SizeOfTable(vo.acCfg.expShop)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.topSp:getPositionY()-self.topSp:getContentSize().height-20-tvY),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,tvY))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function kingBattleOrderDialogTab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return math.ceil(self.tvLen/3)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,350)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local tw=G_VisibleSizeWidth-20
    local posTb={tw*0.25,tw*0.75}
    for i=1,2 do
      local ixs=idx*2+i-1
      if ixs<self.tvLen then
      else
        return cell
      end

      local cellSp = LuaCCSprite:createWithSpriteFrameName("ac_ryml_upBg.png",function()end)
      cellSp:setAnchorPoint(ccp(0.5,0))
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


function kingBattleOrderDialogTab3:initCell(cell,idx)
    local vo=kingBattleVoApi:getAcVo()
    local cfg=vo.acCfg.expShop[idx+1]
    local itemInfo=FormatItem(cfg.r,true,true)[1]

    local fontSize = G_getLS(18,18)
    local fontSize2 = G_getLS(26,26)
    local cellW = cell:getContentSize().width
    local cellH = cell:getContentSize().height

    local centerX = cellW*0.5

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        

        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local costPrice = cfg.cost1
            if kingBattleVoApi:checkIfUnlock() == true then 
                costPrice = cfg.cost2
            end
            local function realSwitchSubTab(fn, data)
                local ret,sData=base:checkServerData(data)
                if sData.data and sData.data.alien then
                    alienTechVoApi:setTechData(sData.data.alien)
                    alienTechVoApi:setResFlag(0)
                end
                if ret==true and sData.data.kingBattle then
                    playerVoApi:setGems(playerVoApi:getGems()-costPrice)
                    FormatItem2(cfg.r,nil,true)
                    if self.parent and self.parent.update then
                        self.parent:update()
                    end
                    self:updateUI()
                    -- G_dadian2("ac_sjbzl_gm_"..(idx+1),1)
                end
            end
            local function sureFun()
                socketHelper:kingBattleOrderBuy(idx+1,1,realSwitchSubTab)
            end
            G_checkGem(costPrice,getlocal("ac_ryml_buyExp_sureTip",{costPrice,itemInfo.num}),self.layerNum,sureFun,function ()
                
            end)
        end
    end

    local icon = CCSprite:createWithSpriteFrameName("ac_ryml_exp.png")
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(centerX,cellH*0.5+15)
    cell:addChild(icon)
   
    local buyLb = GetTTFLabelWrap(getlocal("ac_ryml_buyExp"),18,CCSizeMake(cellW-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    buyLb:setAnchorPoint(ccp(0.5,1))
    buyLb:setPosition(ccp(centerX,cellH-18))
    -- buyLb:setColor(ccc3(245,244,214))
    cell:addChild(buyLb)

    local expLb = GetTTFLabelWrap(getlocal("ac_ryml_exp",{itemInfo.num}),18,CCSizeMake(cellW-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    expLb:setAnchorPoint(ccp(0.5,1))
    expLb:setPosition(ccp(centerX,buyLb:getPositionY()-buyLb:getContentSize().height-4))
    expLb:setColor(ccc3(245,244,214))
    cell:addChild(expLb)

    --原价
    local costStr1 = GetTTFLabelWrap(getlocal("ac_ryml_price1",{cfg.cost1}),16,CCSizeMake(cellW-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    costStr1:setAnchorPoint(ccp(0.5,1))
    costStr1:setPosition(centerX,85)
    cell:addChild(costStr1)
    costStr1:setColor(ccc3(201,150,69))

    --解锁价
    local costStr2 = GetTTFLabelWrap(getlocal("ac_ryml_price2",{cfg.cost2}),18,CCSizeMake(cellW-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    costStr2:setAnchorPoint(ccp(0.5,1))
    costStr2:setPosition(centerX,110)
    cell:addChild(costStr2)
    costStr2:setColor(ccc3(237,210,121))

    local btnItem1=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",touch,idx+1,getlocal("buy"),fontSize2)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    local btn1=CCMenu:createWithItem(btnItem1)
    btn1:setTouchPriority(-(self.layerNum-1)*20-2)
    btnItem1:setScale(0.7)
    btn1:setPosition(ccp(cellW*0.5,24))
    cell:addChild(btn1)

    if kingBattleVoApi:checkIfUnlock() == false then
        btn1:setPositionX(cellW*0.25)
        local function callFun()
            if self.parent and self.parent.update then
                self.parent:update()
            end
            self:updateUI()
        end
        local function touch2()
            require("luascript/script/game/scene/gamedialog/kingBattle/kingBattleOrderUnLockDialog")
            local td = kingBattleOrderUnLockDialog:new(callFun)
            td:init(self.layerNum+1)
        end
        local btnItem2=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",touch2,idx+1,getlocal("ac_ryml_unlockBuy"),fontSize2)
        btnItem2:setAnchorPoint(ccp(0.5,0))
        local btn2=CCMenu:createWithItem(btnItem2)
        btn2:setTouchPriority(-(self.layerNum-1)*20-2)
        btn2:setPosition(ccp(cellW*0.75,btn1:getPositionY()))
        btnItem2:setScale(0.7)
        cell:addChild(btn2)
    else
        local costStr11 = GetTTFLabel(getlocal("ac_ryml_price1",{cfg.cost1}),fontSize)
        local line = CCSprite:createWithSpriteFrameName("redline.jpg")
        line:setScaleX((math.min(costStr11:getContentSize().width,costStr1:getContentSize().width)+10)/line:getContentSize().width)
        line:setScaleY(0.5)
        line:setAnchorPoint(ccp(0.5,0.5))
        line:setPosition(ccp(centerX,costStr1:getPositionY()-costStr1:getContentSize().height*0.5))
        line:setRotation(3)
        cell:addChild(line)
    end
end

function kingBattleOrderDialogTab3:updateUI()
    if self.parent and self.parent:checkCanRefresh() == true then
        if kingBattleVoApi:checkOrderIsActive() == true then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function kingBattleOrderDialogTab3:dispose()
    self.topSp = nil
end