-- vip信息界面的Tab
vipTab={}

function vipTab:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.heightTab={}--存储vip展示信息(num 存储展示信息的总高度，data 存储展示的信息文字)

    self.normalHeight=nil -- 一个VIP按钮的高度
    self.detailBg = nil --显示详细信息的背景框
    self.selectedBgTb = nil--vip的背景框集合
    self.lastSelected = nil --上一次选择显示的vip

    self.vipGiftHeight = nil --一个vip特权礼包的显示高度
    self.vipTitleHeight = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acRechargeFight/acRechargeFight.plist")
    require "luascript/script/config/gameconfig/eliteChallengeCfg"
    return nc
end

function vipTab:init(layerNum,parent,size)
    self.layerNum=layerNum
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255, 0, 0, 100))--
    self.bgLayer:setContentSize(size)
    self.bgLayer:setAnchorPoint(ccp(0,0))

    --VIP详细信息背景
    self.detailBg = LuaCCScale9Sprite:createWithSpriteFrameName("newVip_bg.png",CCRect(49,49,2,2),function ( ... )end)
    self.detailBg:setContentSize(CCSize(self.bgLayer:getContentSize().width - 140,self.bgLayer:getContentSize().height - 20))
    self.detailBg:setAnchorPoint(ccp(0,0))
    self.detailBg:setPosition(ccp(132,10))
    
    --带钻石的背景框
    local goldIcon=CCSprite:createWithSpriteFrameName("rechargeFight_gem.png")
    goldIcon:setAnchorPoint(ccp(0.5,0))
    goldIcon:setPosition(ccp(self.detailBg:getPositionX() + self.detailBg:getContentSize().width/2,10))
    self.bgLayer:addChild(goldIcon)

    self.bgLayer:addChild(self.detailBg)

    local addBg = CCSprite:createWithSpriteFrameName("newVip_bgAdd.png")
    addBg:setAnchorPoint(ccp(0.5,1))
    addBg:setPosition(ccp(self.detailBg:getPositionX() + self.detailBg:getContentSize().width/2,self.detailBg:getPositionY() + self.detailBg:getContentSize().height))
    self.bgLayer:addChild(addBg)
    
    self.vipLevel=playerVoApi:getVipLevel()
   
    self.selectedBgTb = {}
    self.normalHeight=80
    self.vipGiftHeight = 180
    if G_isIphone5() == true or G_isIphoneX() == true then
       self.vipTitleHeight = 55
    else
      self.vipTitleHeight = 65
    end
    local function callBack(...)
       return self:eventHandlerBtns(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(150,self.bgLayer:getContentSize().height - 30),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setAnchorPoint(ccp(0,1))
    self.tv:setPosition(ccp(0,15))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    
    self:showVipDetail(true)

  return self.bgLayer
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function vipTab:eventHandlerBtns(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        return playerVoApi:getMaxLvByKey("maxVip")+1
   elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(400,self.normalHeight)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local selectedBg = CCSprite:createWithSpriteFrameName("newVip_selectedBg.png")
        selectedBg:setAnchorPoint(ccp(0,0.5))
        selectedBg:setPosition(ccp(0,self.normalHeight/2))
        cell:addChild(selectedBg)
        selectedBg:setVisible(false)

        local rect = CCRect(0, 0, 50, 50)
        local capInSet = CCRect(20, 20, 10, 10)
        local function cellClick(object,fn,tag)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if self.lastSelected and self.lastSelected ~= tag then
                  self:showVipDetail(false,tag)
                end
            end
        end
        local vipBtn=LuaCCSprite:createWithSpriteFrameName("newVip_btn"..idx..".png",cellClick)
        vipBtn:setAnchorPoint(ccp(0.5,0.5))
        cell:addChild(vipBtn,1)
        vipBtn:setIsSallow(false)
        vipBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        vipBtn:setPosition(ccp(selectedBg:getContentSize().width/2,self.normalHeight/2))
        vipBtn:setTag(idx)

        local selectedClickBg = LuaCCSprite:createWithSpriteFrameName("newVip_selectedBg.png",cellClick)
        selectedClickBg:setAnchorPoint(ccp(0,0.5))
        selectedClickBg:setPosition(ccp(0,self.normalHeight/2))
        cell:addChild(selectedClickBg)
        selectedClickBg:setIsSallow(false)
        selectedClickBg:setTouchPriority(-(self.layerNum-1)*20-4)
        selectedClickBg:setTag(idx)
        selectedClickBg:setOpacity(0)
        
        self.selectedBgTb[idx + 1] = {selectedBg,vipBtn}
        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function vipTab:eventHandlerDetail(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        if self.lastSelected ~= nil then
          return 1
        end
        return 0
   elseif fn=="tableCellSizeForIndex" then
        local cellHeight,data=self:getCellHeight(self.lastSelected)
        local addHeight = 0
        if base.heroSwitch==1 and base.vipshop==1 then
            local cfg = vipVoApi:getVipCfgByVip(self.lastSelected)
            if cfg and SizeOfTable(cfg) > 0 then
                addHeight =  SizeOfTable(cfg) * self.vipGiftHeight
            end
        end
        return CCSizeMake(self.detailBg:getContentSize().width,cellHeight + addHeight + self.vipTitleHeight)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local detailY
        local cellWidth = self.detailBg:getContentSize().width

        local cellHeight,data=self:getCellHeight(self.lastSelected)

        if base.heroSwitch==1 and base.vipshop==1 then
            local cfg = vipVoApi:getVipCfgByVip(self.lastSelected)
            if cfg and SizeOfTable(cfg) > 0 then
              detailY = cellHeight + SizeOfTable(cfg) * self.vipGiftHeight + self.vipTitleHeight  - self.vipGiftHeight
              for k,v in pairs(cfg) do
                  local function touch(hd,fn,idx)
                  end
                  local vipBgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newVip_itemBg.png",CCRect(61, 75, 1, 1),touch)
                  vipBgSprie:setContentSize(CCSizeMake(cellWidth,self.vipGiftHeight - 2))
                  vipBgSprie:ignoreAnchorPointForPosition(false)
                  vipBgSprie:setAnchorPoint(ccp(0.5,0))
                  vipBgSprie:setTouchPriority(-(self.layerNum-1)*20-1)
                  vipBgSprie:setPosition(ccp(cellWidth/2,detailY))
                  cell:addChild(vipBgSprie,1)
                  
                  local reward=FormatItem(v.reward) or {}
                  local str =  reward[1].name 

                  local titleLb = GetTTFLabel(str,G_subTitleSize)
                  titleLb:setAnchorPoint(ccp(0.5,1))
                  titleLb:setPosition(ccp(vipBgSprie:getContentSize().width/2,vipBgSprie:getContentSize().height - 20))
                  titleLb:setColor(G_subTitleColor)
                  vipBgSprie:addChild(titleLb)

                  local reward2=FormatItem(v.contect) or {}
                  local index = 1  
                  local iconSize = 90    
                  for k2,v2 in pairs(reward2) do
                    local icon=G_getItemIcon(v2,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,true)
                    icon:setTouchPriority(-(self.layerNum-1)*20-8)
                    icon:setPosition(ccp(iconSize/2 + 20 + (index - 1) * (iconSize + 10),iconSize/2+20))
                    vipBgSprie:addChild(icon)
                    index = index + 1
                  end

                  local function onConfirmSell()
                    if self.tvDetail:getIsScrolled()==true then
                      do return end
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if v.vip > playerVoApi:getVipLevel() then
                      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_tip1"),30)
                      do  return end
                    end

                    if playerVoApi:getGems()<v.price then
                      GemsNotEnoughDialog(nil,nil,v.price-playerVoApi:getGems(),self.layerNum+1,v.price)
                    else
                      local function goumaiOrLingquCallback(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                          local libaoReward = FormatItem(v.reward) or {} 
                          for k,v in pairs(libaoReward) do
                            G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                          end

                          if v.price==0 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),30)
                          else
                             smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),30)
                          end
                           
                           playerVoApi:setValue("gems",playerVoApi:getGems()-v.price)
                           vipVoApi:InsertVf(v.id)
                           local vf = vipVoApi:getVf(vf)
                            for k,v in pairs(vf) do
                              vipVoApi:setRealReward(v)
                            end 
                            self.tvDetail:reloadData()
                        end
                      end
                      socketHelper:vipgiftLingquOrGoumai(v.id,goumaiOrLingquCallback)
                    end          
                           
                  end
                  local okItem
                  local str=getlocal("buy")
                  if v.price==0 then
                    str=getlocal("daily_scene_get")
                  end

                  if v.vip<= playerVoApi:getVipLevel() then
                    okItem=GetButtonItem("rechargeChangeBtn.png","rechargeChangeBtn_down.png","rechargeChangeBtn_down.png",onConfirmSell,nil,str,G_t10)
                  else
                    okItem=GetButtonItem("rechargeChangeBtn.png","rechargeChangeBtn_down.png","rechargeChangeBtn_down.png",onConfirmSell,nil,str,G_t10)
                  end
                  
                  local okBtn=CCMenu:createWithItem(okItem)
                  okBtn:setTouchPriority(-(self.layerNum-1)*20-7)
                  okBtn:setAnchorPoint(ccp(1,0.5))
                  
                  vipBgSprie:addChild(okBtn)

                  if v.price~=0 then
                    okBtn:setPosition(vipBgSprie:getContentSize().width-85,40)

                    local redlineXSize = 40
                    local iconPos1 = 5

                    local realCost = CCSprite:createWithSpriteFrameName("IconGold.png")
                    realCost:setAnchorPoint(ccp(0.5,0.5))
                    realCost:setPosition(vipBgSprie:getContentSize().width-85,vipBgSprie:getContentSize().height/2+15)
                    vipBgSprie:addChild(realCost)

                    local realPriceLb = GetTTFLabel(v.realPrice,G_textSize)
                    realPriceLb:setAnchorPoint(ccp(0,0.5))
                    realPriceLb:setPosition(ccp(realCost:getPositionX() + realCost:getContentSize().width/2,vipBgSprie:getContentSize().height/2+15))
                    vipBgSprie:addChild(realPriceLb)
                    realPriceLb:setColor(G_ColorRed)


                    local redLine = CCSprite:createWithSpriteFrameName("redline.jpg")
                    redLine:setAnchorPoint(ccp(0,0.5))
                    redLine:setScaleX((realPriceLb:getContentSize().width + 10)/redLine:getContentSize().width)
                    redLine:setPosition(ccp(realPriceLb:getPositionX()  - 5,vipBgSprie:getContentSize().height/2 + 15))
                    vipBgSprie:addChild(redLine)

                    

                    local dazheCost = CCSprite:createWithSpriteFrameName("IconGold.png")
                    dazheCost:setAnchorPoint(ccp(0.5,0.5))
                    dazheCost:setPosition(vipBgSprie:getContentSize().width-85,vipBgSprie:getContentSize().height/2 - 10)
                    vipBgSprie:addChild(dazheCost)

                    local dazhePriceLb = GetTTFLabel(v.price,G_textSize)
                    dazhePriceLb:setAnchorPoint(ccp(0,0.5))
                    dazhePriceLb:setPosition(dazheCost:getPositionX() + dazheCost:getContentSize().width/2,vipBgSprie:getContentSize().height/2- 10)
                    vipBgSprie:addChild(dazhePriceLb)

                    local offIcon = CCSprite:createWithSpriteFrameName("offIcon.png")
                    offIcon:setAnchorPoint(ccp(0.5,0.5))
                    offIcon:setPosition(dazheCost:getPositionX() - dazheCost:getContentSize().width/2 - offIcon:getContentSize().width/2,vipBgSprie:getContentSize().height/2 + 3)
                    vipBgSprie:addChild(offIcon)
                  else
                    okBtn:setPosition(vipBgSprie:getContentSize().width-85,20 +iconSize/2)
                  end

                  detailY = detailY - self.vipGiftHeight
              end
            end
        end
        
        detailY = cellHeight + self.vipTitleHeight/2
        local titleLb = GetTTFLabel(getlocal("newVip_title",{self.lastSelected}),G_subTitleSize)
        titleLb:setAnchorPoint(ccp(0.5, 0.5))
        titleLb:setColor(G_subTitleColor)
        titleLb:setPosition(ccp(self.detailBg:getContentSize().width/2,detailY))
        cell:addChild(titleLb,1)
        detailY = cellHeight
        
        for k,v in pairs(data) do
          local startIcon = CCSprite:createWithSpriteFrameName("newVip_icon.png")
          startIcon:setAnchorPoint(ccp(0,1))
          startIcon:setPosition(ccp(10,detailY - 5))
          cell:addChild(startIcon)
          local str = ""
          local color --文字颜色
          local value -- 文本替换value
          local beforeValue  -- 上一个vip的值
          local add   --文字后面需要增加的符号，如%
          if type(v) == "table" and v[1] then
              str = v[1]
              if v[2] then
                color = v[2]
              end
              
              if v[3] then
                value = v[3]
              end

              if v[4] then
                beforeValue = v[4]
              end

              if v[5] then
                add = v[5]
              end
          else
              str = v
          end
          local labelW=320
          if G_getCurChoseLanguage()=="ar" then
            labelW=300
          end
          local vipLabel=GetTTFLabelWrap(str,G_textSize,CCSizeMake(labelW, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
          vipLabel:setAnchorPoint(ccp(0,1))
          cell:addChild(vipLabel,1)
          vipLabel:setPosition(ccp(startIcon:getPositionX() + startIcon:getContentSize().width + 5,detailY))
          if color then
             vipLabel:setColor(color)
          end

          if value then
            local value = GetTTFLabel(add == nil and value or value..add,G_textSize)
            cell:addChild(value)
            value:setAnchorPoint(ccp(1,0))
            value:setPosition(ccp(cellWidth - 95,detailY - vipLabel:getContentSize().height))
          end

          if value and beforeValue then
            if beforeValue < value then
              local addIcon = CCSprite:createWithSpriteFrameName("newVip_add.png")
              cell:addChild(addIcon)
              addIcon:setAnchorPoint(ccp(0,0))
              addIcon:setPosition(ccp(cellWidth - addIcon:getContentSize().width - 10, detailY - vipLabel:getContentSize().height + 5))
              local addValue = value - beforeValue
              local addValueLabel = GetTTFLabel(add == nil and "+"..addValue or "+"..addValue..add,G_textSize)
              cell:addChild(addValueLabel)
              addValueLabel:setColor(G_ColorGreenLine)
              addValueLabel:setAnchorPoint(ccp(1,0))
              addValueLabel:setPosition(ccp(cellWidth - 21,detailY - vipLabel:getContentSize().height))
            elseif beforeValue > value then
              local decIcon = CCSprite:createWithSpriteFrameName("newVip_dec.png")
              cell:addChild(decIcon)
              decIcon:setAnchorPoint(ccp(0,0))
              decIcon:setPosition(ccp(cellWidth - decIcon:getContentSize().width - 10, detailY - vipLabel:getContentSize().height))
              local decValue = beforeValue - value
              local decValueLabel = GetTTFLabel(add == nil and "-"..decValue or "-"..decValue..add,G_textSize)
              cell:addChild(decValueLabel)
              decValueLabel:setColor(G_ColorRed)
              decValueLabel:setAnchorPoint(ccp(1,0))
              decValueLabel:setPosition(ccp(cellWidth - 21,detailY - vipLabel:getContentSize().height))
            end
          end
        
          detailY = detailY - vipLabel:getContentSize().height - 13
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

function vipTab:showVipDetail(init,idx)
    if init == true then
        local vipLevel=playerVoApi:getVipLevel()
        idx = vipLevel
    elseif self and self.tv and self.tv:getIsScrolled()==true then
        do
          return
        end
    end

    if idx then
        if self.lastSelected then
          local lastSe = tolua.cast(self.selectedBgTb[self.lastSelected + 1][1],"CCSprite")
          if lastSe then
              lastSe:setVisible(false)
          end
          local lastBtn = tolua.cast(self.selectedBgTb[self.lastSelected + 1][2],"CCSprite")
          if lastBtn then
            lastBtn:stopAllActions()
            local scaleSmall = CCScaleTo:create(0.2,1)
            lastBtn:runAction(scaleSmall)
          end
        end
        self.lastSelected = idx
        local nowSe = tolua.cast(self.selectedBgTb[self.lastSelected + 1][1],"CCSprite")
        if nowSe then
            nowSe:setVisible(true)
        end
        local nowBtn = tolua.cast(self.selectedBgTb[self.lastSelected + 1][2],"CCSprite")
        if nowBtn then
          nowBtn:stopAllActions()
          local scaleBig = CCScaleTo:create(0.2,1.2)
          nowBtn:runAction(scaleBig)
        end
        if self.tvDetail then
          self.tvDetail:reloadData()
        else
          local function callBackDetail(...)
             return self:eventHandlerDetail(...)
          end
          local hdDetail= LuaEventHandler:createHandler(callBackDetail)
          self.tvDetail=LuaCCTableView:createWithEventHandler(hdDetail,self.detailBg:getContentSize(),nil)
          self.tvDetail:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
          self.tvDetail:setAnchorPoint(ccp(0,0))
          self.tvDetail:setPosition(ccp(0,0))
          self.detailBg:addChild(self.tvDetail)
          self.tvDetail:setMaxDisToBottomOrTop(80)
        end
    end
end

function vipTab:getCellHeight(idx)
    local num,strData
    if self.heightTab[idx+1] then
        num=self.heightTab[idx+1].num
        strData=self.heightTab[idx+1].data
    else
        self.heightTab[idx+1]={}
        local function getVipLocal(str,value,prop,idxProp)
              if prop==nil then prop=0 end
              if idxProp==nil then idxProp=0 end
              if value then
                  return getlocal(str,{Split(value,",")[idx+1+idxProp]+prop})
              end
              return getlocal(str)
        end

        local function getVipValue(value,prop,idxProp)
            if prop==nil then prop=0 end
            if idxProp==nil then idxProp=0 end
            local before --上一级的值
            local now = 0 --当前vip的值
            if value then
                local valueArr = Split(value,",")
                if valueArr then
                  now = valueArr[idx+1+idxProp]+prop
                  if idx > 0 then
                    before = valueArr[idx+idxProp]+prop
                  end
                end
            end
            return {now,before}
        end

        local data={}
        local valueTab
        if idx == 0 then
            table.insert(data,{getlocal("newVIPStr3"),nil,0})
        elseif idx > 0 then
            table.insert(data,{getVipLocal("VIPStr8",playerCfg.gem4vip,0,-1), G_ColorGreenLine})
            valueTab  = getVipValue(playerCfg.vip4BuildQueue,-2)
            table.insert(data,{getlocal("newVIPStr3"),nil,valueTab[1],valueTab[2]})
        end
        valueTab = getVipValue(playerCfg.vip4DailyBuyEnergyQueue)
        table.insert(data,{getlocal("newVIPStr4"),nil,valueTab[1],valueTab[2]})

        if idx == 0 then
            table.insert(data,{getlocal("newVIPStr6"),nil,0})
        elseif idx > 0 then
            valueTab = getVipValue(playerCfg.vip4BuildQueue)
            table.insert(data,{getlocal("newVIPStr6"),nil,valueTab[1]-2,idx > 1 and (valueTab[2]-2) or 0})
        end
        valueTab = getVipValue(playerCfg.actionFleets)
        table.insert(data,{getlocal("newVIPStr7"),nil,valueTab[1],valueTab[2]})

         if eliteChallengeCfg and base.ifAccessoryOpen==1 then
            if eliteChallengeCfg.resetNum and eliteChallengeCfg.resetNum[idx+1] then
                local ecResetNum=eliteChallengeCfg.resetNum[idx+1]
                if ecResetNum and ecResetNum>0 then
                    local before = idx > 0 and eliteChallengeCfg.resetNum[idx] or 0
                    table.insert(data,{getlocal("newVIPStr10"),nil,ecResetNum,before})
                end
            end
         end

         if arenaCfg and base.ifMilitaryOpen==1 then
            local key = "vip"..idx
            local num =arenaCfg.buyChallengingTimes[key]
            local before = arenaCfg.buyChallengingTimes["vip"..(idx - 1)]
            if base.ma==1 then
                num = arenaCfg.buyChallengingTimes2[key]
                before = arenaCfg.buyChallengingTimes2["vip"..(idx - 1)]
            end
            table.insert(data,{getlocal("newVIPStr11"),nil,num,before})
         end

         --vip相关的其他配置
         -- vipRelatedCfg={
         --     createAllianceGems={1,0},   --vip1以上:用金币建立军团免费
         --     addCreateProps={2,6},       -- vip2以上:装置车间增加可制作物品：5种中型资源开采，急速前行
         --     raidEliteChallenge={4,1},   --vip4以上:自动扫荡补给线
         --     freeSeniorLotteryNum={5,1}, --vip5以上:高级抽奖每日免费一次
         --     protectResources={7,2},     --vip7以上:仓库资源保护量加倍*2
         --     donateAddNum={9,2},         --vip9以上:每日捐献次数上限增加2次
         -- },
         local vipRelatedCfg=playerCfg.vipRelatedCfg or {}
         local createAllianceGems=vipRelatedCfg.createAllianceGems or {}
         local addCreateProps=vipRelatedCfg.addCreateProps or {}
         local raidEliteChallenge=vipRelatedCfg.raidEliteChallenge or {}
         local freeSeniorLotteryNum=vipRelatedCfg.freeSeniorLotteryNum or {}
         local protectResources=vipRelatedCfg.protectResources or {}
         local donateAddNum=vipRelatedCfg.donateAddNum or {}
         local reportLockNum = vipRelatedCfg.lockmailNum or {}
         local vipPrivilegeSwitch=base.vipPrivilegeSwitch or {}
         if idx==1 then
           table.insert(data,getlocal("VIPStr29"))
         end
         
         --创建军团不花金币
         if vipPrivilegeSwitch.vca==1 then
             if createAllianceGems[1] and idx==createAllianceGems[1] then
                table.insert(data,getlocal("VIPStr12"))
             end
         end
         -- vip 增加战斗经验
         if vipPrivilegeSwitch.vax==1 then
             if playerCfg.vipForAddExp[idx+1] and playerCfg.vipForAddExp[idx+1]>0 then
                local before = idx > 0 and playerCfg.vipForAddExp[idx] or 0
                table.insert(data,{getlocal("newVIPStr13"),nil,playerCfg.vipForAddExp[idx+1]*100,before * 100,"%"})
             end
         end
         --装置车间增加可制造物品
         if vipPrivilegeSwitch.vap==1 then
             if idx==addCreateProps[1] then
                table.insert(data,getlocal("VIPStr14"))
             end
         end
         --配件合成概率提高
         if vipPrivilegeSwitch.vea==1 then
             if playerCfg.vipForEquipStrengthenRate[idx+1] and playerCfg.vipForEquipStrengthenRate[idx+1]>0 then
                local before = idx > 0 and playerCfg.vipForEquipStrengthenRate[idx] or 0
                table.insert(data,{getlocal("newVIPStr15"),nil,playerCfg.vipForEquipStrengthenRate[idx+1]*100, before * 100,"%"})
             end
         end
         --精英副本扫荡
         if vipPrivilegeSwitch.vec==1 then
             if idx==raidEliteChallenge[1] and base.ifAccessoryOpen==1 then
                table.insert(data,getlocal("VIPStr16"))
             end
         end
         --高级抽奖每日免费1次
         if vipPrivilegeSwitch.vfn==1 then
             if idx==freeSeniorLotteryNum[1] then
                local str = getlocal("VIPStr17")
                if base.harmonyversion == 1 then
                  str = getlocal("harmony_VIPStr17")
                elseif G_getBHVersion()==2 then
                  str = getlocal("newVIPStr17")
                end
                table.insert(data,str)
             end
         end
         --仓库保护资源量
         if vipPrivilegeSwitch.vps==1 then
             if idx==protectResources[1] then
                table.insert(data,getlocal("VIPStr18"))
             end
         end
         --每日捐献次数上限
         if vipPrivilegeSwitch.vdn==1 then
             if idx==donateAddNum[1] and base.isAllianceSkillSwitch==1 then
                local addNum=donateAddNum[2]
                if addNum>0 then
                    table.insert(data,{getlocal("newVIPStr19"),nil,addNum})
                end
             end
         end
         local productTankSpeed=playerCfg.productTankSpeed[idx+1]
         if productTankSpeed>0 then
            local productTankSpeedStr = productTankSpeed*100
            local before = idx > 0 and  playerCfg.productTankSpeed[idx] or 0
            table.insert(data,{getlocal("newVIPStr20"),nil,productTankSpeedStr,before * 100, "%"})
         end

         local refitTankSpeed=playerCfg.refitTankSpeed[idx+1]
         if refitTankSpeed>0 then
            local refitTankSpeedStr = refitTankSpeed*100
            local before = idx > 0 and playerCfg.refitTankSpeed[idx] or 0
            table.insert(data,{getlocal("newVIPStr21"),nil,refitTankSpeedStr,before * 100, "%"})
         end

         local tecSpeed=playerCfg.tecSpeed[idx+1]
         if tecSpeed>0 then
            local tecSpeedStr = tecSpeed*100
            local before = idx > 0 and playerCfg.tecSpeed[idx] or 0
            table.insert(data,{getlocal("newVIPStr22"),nil,tecSpeedStr, before * 100, "%"})
         end

         local commandedSpeed=playerCfg.commandedSpeed[idx+1]
         if commandedSpeed>0 then
            local commandedSpeedStr = commandedSpeed*100
            local before = idx > 0 and playerCfg.commandedSpeed[idx] or 0
            table.insert(data,{getlocal("newVIPStr23"),nil,commandedSpeedStr,before * 100, "%"})
         end

         local marchSpeed=playerCfg.marchSpeed[idx+1]
         if marchSpeed>0 then
            local marchSpeedStr = marchSpeed*100
            local before = idx > 0 and playerCfg.marchSpeed[idx] or 0
            table.insert(data,{getlocal("newVIPStr24"),nil,marchSpeedStr,before * 100,"%"})
         end

         local warehouseStorage=playerCfg.warehouseStorage[idx+1]
         if warehouseStorage>0 then
            local warehouseStorageStr = warehouseStorage*100
            local before = idx > 0 and playerCfg.warehouseStorage[idx] or 0
            table.insert(data,{getlocal("newVIPStr25"),nil,warehouseStorageStr,before * 100, "%"})
         end

         if  idx==playerCfg.vipRelatedCfg.allianceDuplicateNum[1] then
             table.insert(data,{getlocal("newVIPStr28"),nil,2})
         end

         if  idx==playerCfg.vipRelatedCfg.storyLoss[1] then
            local storyLoss= playerCfg.vipRelatedCfg.storyLoss[2]*100
            table.insert(data,{getlocal("newVIPStr26"),nil,storyLoss,0,"%"})
         end
         
         if  idx==playerCfg.vipRelatedCfg.storyPhysical[1] then
            table.insert(data,getlocal("VIPStr27"))
         end

         if  idx>=9 and base.heroSwitch==1 and base.expeditionSwitch==1 then
            table.insert(data,{getlocal("newVIPStr30"),nil,2})
         end
         
         if elitePointVoApi and elitePointVoApi:getElitePointSwitch()==true then
            local canBuyNum = 0
            local before
            if elitePointCfg and elitePointCfg.commonCfg and elitePointCfg.commonCfg.resetNum then
                canBuyNum = elitePointCfg.commonCfg.resetNum[idx+1]
                before = idx > 0 and elitePointCfg.commonCfg.resetNum[idx] or nil
            end
            table.insert(data,{getlocal("newVIPStr31"),nil,canBuyNum,before})
         end
        --战报锁定
        if base.lockEmail == 1 then
            local before = 0
            for k1,v1 in pairs(reportLockNum) do
                if v1 and k1 == idx and v1 > 0 then
                    before = v1
                end
            end

            for k,v in pairs(reportLockNum) do
                if v and k == (idx+1) and v > 0 then
                    table.insert(data,{getlocal("report_lockWithVip"),nil,v,before})
                end
            end
        end

         --攻打叛军的体力购买次数
        if base.isRebelOpen==1 then
            local vipBuyLimit=rebelCfg.vipBuyLimit[idx+1]
            local before = 0
            if idx > 0 then
               before = rebelCfg.vipBuyLimit[idx]
            else
               before = vipBuyLimit
            end
            -- local vStr40=getVipLocal("VIPStr40",{vipBuyLimit},nil,nil,true)
            -- insertVipData(40,2,vipData,vStr40,nil,rebelCfg.vipBuyLimit)
            table.insert(data,{getlocal("VIPStrForRebel"),nil,vipBuyLimit,before})
        end
        
        --todo 装备探索关卡扫荡的Vip限制删掉
        -- if idx>=playerCfg.vipRelatedCfg.hchallengeSweepNeedVip and base.he==1 then
        --     local raidNum = hChallengeCfg.sweepNum
        --     local before = 0
        --     if idx > playerCfg.vipRelatedCfg.hchallengeSweepNeedVip then
        --        before = raidNum
        --     end
        --     table.insert(data,{getlocal("VIPStr35"),nil,raidNum,before})
        -- end
        if base.he==1 then
          local resetNum=hChallengeCfg.resetNum[idx+1]
          local before = 0
          if idx > 0 then
             before = hChallengeCfg.resetNum[idx]
          end
          table.insert(data,{getlocal("VIPStr36"),nil,resetNum,before})
        end

        if base.alien==1 and base.alienShopSwitch==1 then
            local vipBuyLimit=alienShopCfg.refreshCount4Vip[idx+1]
            local before = 0
            if idx > 0 then
               before = alienShopCfg.refreshCount4Vip[idx]
            else
               before = vipBuyLimit
            end
            table.insert(data,{getlocal("VIPStrForAlienShop"),nil,vipBuyLimit,before})
        end

        -- 免费加速
        if base.fs==1 then
            local vipLevel = idx
            local freeTime = playerVoApi:getFreeTime(vipLevel)
            vipLevel = (vipLevel-1)<0 and 0 or (vipLevel-1)
            local beforeTime = playerVoApi:getFreeTime(vipLevel)
            if freeTime>0 then
                if beforeTime<=0 then
                    beforeTime = freeTime
                end
                table.insert(data,{getlocal("VIPStr37"),nil,freeTime,beforeTime,"s"})
            end
        end

        -- 异星武器  
        if base.alienWeaponSwitch==1 then
            -- 掠夺次数
            local vipBuyLimit=alienWeaponTradingCfg.vip4RobNum[idx+1]
            local before = 0
            if idx > 0 then
               before = alienWeaponTradingCfg.vip4RobNum[idx]
            else
               before = vipBuyLimit
            end
            table.insert(data,{getlocal("alienWeapon_rob_num_for_vip"),nil,vipBuyLimit,before})

            -- 神秘探索
            vipBuyLimit=alienWeaponSecretSeaCfg.num[idx+1]
            before = 0
            if idx > 0 then
               before = alienWeaponSecretSeaCfg.num[idx]
            else
               before = vipBuyLimit
            end
            table.insert(data,{getlocal("alienWeapon_explore_num_for_vip"),nil,vipBuyLimit,before})
        end

        -- 超时空补给舰
        if base.tenderSwitch==1 then
            -- 任务栏数
            local vipBuyLimit=tenderCfg.main.taskPlace[idx]
            local before = 0
            if idx > 0 then
               before = tenderCfg.main.taskPlace[idx-1]
            else
               before = vipBuyLimit
            end
            table.insert(data,{getlocal("tender_task_slot_vip"),nil,vipBuyLimit,before})
        end

        if idx>=2 then
            table.insert(data,getlocal("VIPStrInclude",{idx-1}))
        end

         num = 0
         local vipCellLabel
        local labelW=320
        if G_getCurChoseLanguage()=="ar" then
            labelW=300
        end
         for k,v in pairs(data) do
            if type(v) == "table" and v[1] then
              vipCellLabel=GetTTFLabelWrap(v[1],G_textSize,CCSizeMake(labelW, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
              num=num+vipCellLabel:getContentSize().height + 13
            else
              vipCellLabel=GetTTFLabelWrap(v,G_textSize,CCSizeMake(labelW, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
              num=num+vipCellLabel:getContentSize().height + 13
            end
         end
        self.heightTab[idx+1].num= num
        self.heightTab[idx+1].data=data
        strData=data
    end
    return num,strData
end

function vipTab:tick()
  -- body
end

function vipTab:dispose()
    self.bgLayer=nil
    self.heightTab=nil

    self.normalHeight=nil
    self.detailBg = nil
    self.selectedBgTb = nil
    self.lastSelected = nil
    self.vipGiftHeight = nil
    self.vipTitleHeight = nil
    self=nil
end
