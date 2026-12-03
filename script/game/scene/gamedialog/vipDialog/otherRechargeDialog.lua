otherRechargeDialog=commonDialog:new()

function otherRechargeDialog:new(index)
    local nc=commonDialog:new()
    setmetatable(nc,self)
    self.__index=self
    self.selectIndex=0
    self.cellHight=120
    self.goldCfg={}
    self.moneyIndex=index
    return nc
end


--设置对话框里的tableView
function otherRechargeDialog:initTableView()
	local Cfg = vipVoApi:getOtherRechargeCfg(self.moneyIndex)
    self.moneyList=Cfg["money"]
    self.showMoneyList=Cfg["showMoney"]
    self.goldCfg=Cfg["gold"]
    self.moneyType=Cfg["moneyType"]

    -- self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSize.width-20,G_VisibleSize.height-100))
    
    -- self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-40))
    
    self.panelLineBg:setVisible(false)
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-110),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(5,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function otherRechargeDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.moneyList)
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,120)
       return tmpSize
   elseif fn=="tableCellAtIndex" then

   		local cell=CCTableViewCell:new()
       cell:autorelease()
   		local rect = CCRect(0, 0, 50, 50);
	    local capInSet = CCRect(20, 20, 10, 10);
	    local function cellClick(hd,fn,idx)
	      --   return self:cellClick(idx)
	    end
	     local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
	     backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20, self.cellHight-4))
	     backSprie:ignoreAnchorPointForPosition(false);
	     backSprie:setAnchorPoint(ccp(0,0));
	     backSprie:setTag(1000+idx)
	     backSprie:setIsSallow(false)
	     backSprie:setTouchPriority(-(self.layerNum-1)*20-2)


   		local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
   		goldIcon:setAnchorPoint(ccp(0,0.5))
   		goldIcon:setPosition(20,backSprie:getContentSize().height/2)
   		backSprie:addChild(goldIcon)
   		goldIcon:setScale(1.5)

   		local gold=self.goldCfg[idx+1]
   		local moneylb = GetTTFLabel(gold,30)
   		moneylb:setAnchorPoint(ccp(0.5,0.5))
   		moneylb:setPosition(120,backSprie:getContentSize().height/2)
   		backSprie:addChild(moneylb)
   		moneylb:setColor(G_ColorYellow)

      local descText = ""
      if G_curPlatName()=="0" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005" then
        descText="Berlian"
      elseif G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
          descText="алмазов"
      end
   		local desc = GetTTFLabel(descText,30)
   		desc:setAnchorPoint(ccp(0.5,0.5))
   		desc:setPosition(backSprie:getContentSize().width/2-80,backSprie:getContentSize().height/2)
   		backSprie:addChild(desc)

      if G_curPlatName()=="0" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005" then
          local money =self.showMoneyList[idx+1]
          local costMoney=GetTTFLabel(tostring(self:FormatNumber(tonumber(money))),30)
          costMoney:setAnchorPoint(ccp(0,0.5))
          costMoney:setPosition(backSprie:getContentSize().width/2,backSprie:getContentSize().height/2)
          backSprie:addChild(costMoney)
      end

   		local function rechargeHandler(tag,object)
   			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
					do
						return
					end
				end
				PlayEffect(audioCfg.mouseClick)
				if G_curPlatName()=="0" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005" then
					      local index = idx+1
            		local otherCfg = vipVoApi:getOtherRechargeCfg(self.moneyIndex)
                local itemId=otherCfg["productID"][tonumber(index)]
                local ext2=otherCfg["gold"][tonumber(index)]
                local itemDesc=ext2..getlocal("gem")
                local currency=otherCfg["moneyType"]
                local mPrice=otherCfg["money"][tonumber(index)]
                local ext1 = tostring(self.moneyIndex)

                if G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
                    ext1="2"
                end 
					     AppStorePayment:shared():buyItemByTypeForAndroid(itemId,itemDesc,currency,mPrice,1,"",base.curZoneID,ext1,ext2);
				end
			end
		end

      local btnText = getlocal("recharge")
      if G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
        btnText="Платеж"
      elseif G_curPlatName()=="0" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005" then
        btnText="Oke"
      end
   		local otherthirdRechargeBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",rechargeHandler,444,btnText,28)
        local otherthirdRechargeBtnMenu=CCMenu:createWithItem(otherthirdRechargeBtn)
        otherthirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        otherthirdRechargeBtnMenu:setPosition(ccp(backSprie:getContentSize().width-100,backSprie:getContentSize().height/2))
        backSprie:addChild(otherthirdRechargeBtnMenu)

        cell:addChild(backSprie,1)
       return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function otherRechargeDialog:FormatNumber(number)
  --  千=rb，例如：50000=50rb
  --  百万=jt，例如：5000000=5jt

    number=math.floor(number)
    local numLength = string.len(number)
    local strNum = number .. ""

    if numLength>3 and numLength<=6 then
        strNum = string.format("%."..(3-numLength%3).."f", number/(10^3))
        print("strNum",strNum)
      if numLength==6 then
          strNum = string.sub(strNum, 0, 3) .. "rb"
      else
       strNum = string.sub(strNum, 0, 4) .. "rb"
      end
    elseif numLength>6 and numLength<=9 then
        strNum = string.format("%."..(3-numLength%3).."f", number/(10^6))
      if numLength==9 then
            strNum = string.sub(strNum, 0, 3) .. "jt"
      else
        strNum = string.sub(strNum, 0, 4) .. "jt"
      end
    end
    
    if numLength>3 then
        if string.sub(strNum, -2, -2)=="." then
            strNum = string.sub(strNum, 0, -3) .. string.sub(strNum, -1, -1)
        end
    end
    return strNum
end

function otherRechargeDialog:dispose()
    self.selectIndex=nil
    self.moneyIndex=nil
    self.cellHight=nil
    self.goldCfg=nil
    self.showMoneyList=nil
    self.bgLayer=nil
    self=nil
end



