rechargeMovgaThirdpay=commonDialog:new()

function rechargeMovgaThirdpay:new(ispaypal)
	local nc=commonDialog:new()
    setmetatable(nc,self)
    self.__index=self

    self.ispaypal=ispaypal or 0
	self.selectIndex=2
	return nc
end

--设置对话框里的tableView
function rechargeMovgaThirdpay:initTableView()
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
    self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20,G_VisibleSize.height-95))

    local payCfg=G_getPayCfg("thirdPayCfg")
    local hotSellCfg=thirdPayCfg.recharge.hotSell
    self.selectIndex=tonumber(hotSellCfg[1])
	local function callBack(...)
		return self:eventHandler(...)
	end
	local tvHight = G_VisibleSizeHeight-250
	local tvPosY = 140
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,tvHight),nil)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setAnchorPoint(ccp(0,1))
	self.tv:setPosition(ccp(10,tvPosY))
    self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(120)


    -- local descLb=GetTTFLabelWrap(getlocal("recharge_moreOffer_desc"),25,CCSizeMake(self.bgLayer:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- descLb:setAnchorPoint(ccp(0.5,0.5))
    -- descLb:setPosition(self.bgLayer:getContentSize().width/2,80)
    -- self.bgLayer:addChild(descLb)
    -- descLb:setColor(G_ColorRed)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function rechargeMovgaThirdpay:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local payCfg=G_getPayCfg("thirdPayCfg")
        local sortCfg=payCfg.recharge.indexSort
        local  num=math.ceil(SizeOfTable(sortCfg)/2)
        return num
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,220)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
            local num = 0
            local maxNum = 2--一行显示的个数
            local payCfg=G_getPayCfg("thirdPayCfg")
            local sortCfg=payCfg.recharge.indexSort
            if idx == math.ceil(SizeOfTable(sortCfg)/2) - 1 then
                maxNum = SizeOfTable(sortCfg) - idx * 2 -- 最后一行剩余的显示个数
            end

            for i=1,maxNum do
                local index=idx * 2 + i
                local rect = CCRect(0, 0, 50, 50)
                local capInSet = CCRect(20, 20, 10, 10)
                local function cellClick(hd,fn,index1)
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                                do
                                    return
                                end
                        end
                        PlayEffect(audioCfg.mouseClick)
                        self.lastSelectIndex = self.selectIndex 
                        self.selectIndex=tonumber(index1)-1000
                        local recordPoint = self.tv:getRecordPoint()
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)
                        if base.thirdPay and base.thirdPay==1 and platCfg.platCfgThirdPayRechargeUrl[G_curPlatName()] and G_isShowThirdPayBtn()==true then
                            local zoneid = tostring(base.curZoneID)
                            local uid = tostring(playerVoApi:getUid())
                            local userName=tostring(playerVoApi:getPlayerName())
                            local tmpStoreCfg=payCfg.platCfgStoreCfg[G_curPlatName()]
                            local country = "DE"
                            local currency= "EUR"
                            local moneyName = GetMoneyName()
                            if moneyName then
                                local arr = Split(moneyName,"_")
                                if arr and arr[2] then
                                    country=arr[2]
                                end
                                if arr and arr[1] then
                                    currency=arr[1]
                                end
                            end
                            local price = tmpStoreCfg["money"][GetMoneyName()][self.selectIndex]
                            local gold = tmpStoreCfg["gold"][self.selectIndex]
                            local productID= tostring(payCfg.platPaymentItemID[G_curPlatName()][self.selectIndex])
                            local platformID = (base.platformUserId==nil and G_getTankUserName() or base.platformUserId);     --用户的平台ID
                            if platformID and Split(platformID,"_")[2] then
                                platformID=Split(platformID,"_")[2]
                            end
                            local thirdPayUrl=platCfg.platCfgThirdPayRechargeUrl[G_curPlatName()].."?game_server_id="..zoneid.."&game_user_id="..uid.."&game_user_name="..G_urlEncode(userName).."&mobile=1&country="..country.."&currency="..currency.."&amount="..price.."&game_coin_amout="..gold.."&product_id="..productID.."&platform_user_id="..platformID.."&is_web_paypal="..self.ispaypal
                            local action = "openUrl"
                            if (G_curPlatName()=="9005002" and G_Version>=9) or G_curPlatName()=="9005047" then
                                action = "openUrlInAppWithoutClose"
                            end
                            local tmpTb={}
                            tmpTb["action"]=action
                            tmpTb["parms"]={}
                            tmpTb["parms"]["url"]=G_getIsMustHttps(thirdPayUrl)
                            local cjson=G_Json.encode(tmpTb)
                            G_accessCPlusFunction(cjson)
                        end
                        
                        
                    end
                end
                
                local vipRechargeSprie
                if self.selectIndex==index then
                    vipRechargeSprie=LuaCCSprite:createWithSpriteFrameName("rechargeSelectBg.png",cellClick)
                    local scaleToBig=CCScaleTo:create(0.25, 1.1)
                    vipRechargeSprie:runAction(scaleToBig)
                else
                    vipRechargeSprie=LuaCCSprite:createWithSpriteFrameName("rechargeNormalBg.png",cellClick)
                    if self.lastSelectIndex and self.lastSelectIndex == index then
                        vipRechargeSprie:setScale(1.1)
                       local scaleToSmall=CCScaleTo:create(0.25, 1)
                        vipRechargeSprie:runAction(scaleToSmall)
                    end
                end
                if i == 1 then
                    vipRechargeSprie:setPosition(ccp((self.bgLayer:getContentSize().width-20)/2 - vipRechargeSprie:getContentSize().width/2 - 10,7+vipRechargeSprie:getContentSize().height/2))
                else
                    vipRechargeSprie:setPosition(ccp((self.bgLayer:getContentSize().width-20)/2 + vipRechargeSprie:getContentSize().width/2 + 10,7+vipRechargeSprie:getContentSize().height/2))
                end                
                vipRechargeSprie:ignoreAnchorPointForPosition(false)
                vipRechargeSprie:setAnchorPoint(ccp(0.5,0.5))
                vipRechargeSprie:setIsSallow(false)
                vipRechargeSprie:setTouchPriority(-(self.layerNum-1)*20-2)
                vipRechargeSprie:setTag(1000+index)
                cell:addChild(vipRechargeSprie)
                
                local  tmpStoreCfg=payCfg.platCfgStoreCfg[G_curPlatName()]
                local mType=tmpStoreCfg["moneyType"][GetMoneyName()]
                local mPrice=tmpStoreCfg["money"][GetMoneyName()][index]
                local priceStr =getlocal("buyGemsPrice2",{mType,mPrice})
                if G_isKakao()==true then
                    priceStr =getlocal("buyGemsPrice2",{mPrice,mType})
                end
                local buyGemsPrice=GetTTFLabel(priceStr,28)
                buyGemsPrice:setAnchorPoint(ccp(0.5,0.5))
                buyGemsPrice:setPosition(ccp(vipRechargeSprie:getContentSize().width/2,28))
                vipRechargeSprie:addChild(buyGemsPrice,1)
                -- buyGemsPrice:setColor(G_ColorGreen)

                -----------------------------------------------------------------
                

                local hotSellCfg=payCfg.recharge.hotSell
                local bestSellCfg=payCfg.recharge.bestSell
                local hotIcon,cheapIcon
                local lbSize=22
                if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="ru" then
                    lbSize=15
                end
                for k,v in pairs(hotSellCfg) do
                    if tostring(index)==tostring(v) then
                        hotIcon = CCSprite:createWithSpriteFrameName("rechargeRedTip.png")
                        hotIcon:setAnchorPoint(ccp(1,1))
                        hotIcon:setPosition(ccp(vipRechargeSprie:getContentSize().width,vipRechargeSprie:getContentSize().height))
                        vipRechargeSprie:addChild(hotIcon)

                       local hotText=getlocal("hotSell")
                        local hotStr=GetTTFLabel(hotText,lbSize)
                        hotStr:setAnchorPoint(ccp(0.5,1))
                        hotStr:setPosition(ccp(hotIcon:getContentSize().width/2,hotIcon:getContentSize().height - 3))
                        hotIcon:addChild(hotStr,1)
                        hotStr:setColor(G_ColorYellow)

                    end
                end
                for k,v in pairs(bestSellCfg) do
                    
                    if tostring(index)==tostring(v) then
                        cheapIcon = CCSprite:createWithSpriteFrameName("rechargeYellowTip.png")
                        cheapIcon:setAnchorPoint(ccp(1,1))
                        cheapIcon:setPosition(ccp(vipRechargeSprie:getContentSize().width,vipRechargeSprie:getContentSize().height))
                        vipRechargeSprie:addChild(cheapIcon)
                        
                        local cheapStr=GetTTFLabel(getlocal("best"),lbSize)
                        cheapStr:setAnchorPoint(ccp(0.5,1))
                        cheapStr:setPosition(ccp(cheapIcon:getContentSize().width/2,cheapIcon:getContentSize().height -3))
                        cheapIcon:addChild(cheapStr,1)
                        cheapStr:setColor(G_ColorYellow)

                        isShowBestSell = true
                    end
                end
                -----------------------------------------------------------------
                
                if tmpStoreCfg["goldPreferential"][index]~="" then
                    
                    local disParent
                    if hotIcon then
                        disParent = hotIcon      
                    elseif cheapIcon then
                        disParent = cheapIcon
                    else
                        disParent = CCSprite:createWithSpriteFrameName("rechargeGreenTip.png")
                        disParent:setAnchorPoint(ccp(1,1))
                        disParent:setPosition(ccp(vipRechargeSprie:getContentSize().width,vipRechargeSprie:getContentSize().height))
                        vipRechargeSprie:addChild(disParent)

                        local discountStr=GetTTFLabel(getlocal("recharge_youhui"),lbSize)
                        discountStr:setAnchorPoint(ccp(0.5,1))
                        discountStr:setPosition(ccp(disParent:getContentSize().width/2,disParent:getContentSize().height - 3))
                        disParent:addChild(discountStr,1)
                        discountStr:setColor(G_ColorYellow)
                    end
                    local buyGemsDiscount=GetTTFLabel(getlocal("recharge_discount",{tmpStoreCfg["goldPreferential"][index]}),20)
                    buyGemsDiscount:setAnchorPoint(ccp(1,1))
                    buyGemsDiscount:setPosition(ccp(disParent:getContentSize().width-5,disParent:getContentSize().height - 30))
                    buyGemsDiscount:setColor(G_ColorYellow)
                    if platCfg.platCfgStoreShowDisCount[G_curPlatName()]==nil then
                        disParent:addChild(buyGemsDiscount,1)
                    end
                end

                -- local buyGemsNum=GetBMLabel(tmpStoreCfg["gold"][index],G_GoldFontSrc2,22)
                -- buyGemsNum:setAnchorPoint(ccp(0.5,0.5))
                -- buyGemsNum:setPosition(ccp(vipRechargeSprie:getContentSize().width/2,70))
                -- vipRechargeSprie:addChild(buyGemsNum,1)
                -- buyGemsNum:setScale(0.8)
                local oldGold = tmpStoreCfg["oldgold"][index]
                local addGold = tostring(tonumber(tmpStoreCfg["gold"][index])-tonumber(oldGold))
                local buyGemsNum=GetBMLabel(oldGold,G_GoldFontSrc2,22)
                buyGemsNum:setAnchorPoint(ccp(1,0.5))
                buyGemsNum:setPosition(ccp(vipRechargeSprie:getContentSize().width/2+15,70))
                vipRechargeSprie:addChild(buyGemsNum,1)
                buyGemsNum:setScale(0.8)

                local buyGemsNum2=GetBMLabel("+"..addGold,G_GoldFontSrc2,22)
                buyGemsNum2:setAnchorPoint(ccp(0,0.5))
                buyGemsNum2:setPosition(ccp(vipRechargeSprie:getContentSize().width/2+20,70))
                buyGemsNum2:setScale(0.6)
                vipRechargeSprie:addChild(buyGemsNum2,1)
                -- buyGemsNum2:setColor(G_ColorRed)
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


function rechargeMovgaThirdpay:tick()
	
end

function rechargeMovgaThirdpay:dispose()
	self.bgLayer=nil
	self.tv=nil
	self.layerNum=nil
	self.selectIndex=nil
    self.lastSelectIndex = nil
	self=nil
end
