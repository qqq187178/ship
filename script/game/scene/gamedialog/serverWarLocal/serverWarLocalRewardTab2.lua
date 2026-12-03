serverWarLocalRewardTab2={}

function serverWarLocalRewardTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.cellHeght=200
    self.hSpace=20
    self.maskSp=nil
    self.descLb=nil
    self.myFeatLb=nil
    
    return nc
end

function serverWarLocalRewardTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initDesc()
    self:initTableView()
    return self.bgLayer
end

function serverWarLocalRewardTab2:initDesc()

    local descFontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        descFontSize =22
    end

	local myFeatDescLb=GetTTFLabel(getlocal("serverwar_my_point"),descFontSize)
    myFeatDescLb:setColor(G_ColorServerLocalBlue)
    myFeatDescLb:setAnchorPoint(ccp(0,0.5))
    myFeatDescLb:setPosition(ccp(30,G_VisibleSizeHeight-180-self.hSpace))
    self.bgLayer:addChild(myFeatDescLb)

    -- 积分图标
    local pointSp = CCSprite:createWithSpriteFrameName("swl_reward_point.png")
    pointSp:setAnchorPoint(ccp(0,0.5))
    pointSp:setPosition(ccp(myFeatDescLb:getPositionX()+myFeatDescLb:getContentSize().width+5,myFeatDescLb:getPositionY()-3))
    self.bgLayer:addChild(pointSp)

    self.myFeatLb=GetTTFLabel(serverWarLocalVoApi:getPoint(),descFontSize)
    self.myFeatLb:setAnchorPoint(ccp(0,0.5))
    self.myFeatLb:setPosition(ccp(pointSp:getPositionX()+pointSp:getContentSize().width+5,myFeatDescLb:getPositionY()))
    self.bgLayer:addChild(self.myFeatLb)

    local endTime=serverWarLocalVoApi.endTime
    local cdTime=endTime-base.serverTime
    if cdTime<0 then
        cdTime=0
    end
    local str=getlocal("serverWarLocal_shop_desc",{G_getTimeStr(cdTime)})
    self.descLb=GetTTFLabelWrap(str,descFontSize,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.descLb:setAnchorPoint(ccp(0,0.5))
    self.descLb:setPosition(ccp(30,G_VisibleSizeHeight-225-self.hSpace-20))
    self.descLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(self.descLb)
end

function serverWarLocalRewardTab2:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,self.bgLayer:getContentSize().height-290-self.hSpace-35),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(25,30))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function serverWarLocalRewardTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local shopList=serverWarLocalVoApi:getShopList()
        local num=SizeOfTable(shopList)
        return num
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth-50,self.cellHeght)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(20,20,10,10),function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-55,self.cellHeght-10))
        backSprie:setPosition(ccp((G_VisibleSizeWidth-50)/2,self.cellHeght/2))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

        local showList=serverWarLocalVoApi:getShopList()
        local shopVo=showList[idx+1]
        local id=shopVo.id
        local num=shopVo.num or 0
        
        local shopItems=serverWarLocalVoApi:getShopItems()
        local cfg=shopItems[id]
        local rewardTb=FormatItem(cfg.reward)
        local price=cfg.price
        local maxNum=cfg.buynum
        local warTechID=cfg.warTech -- 需要解锁的天梯科技点

        local fontSize = 25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            fontSize =22
        end

        local nameStrTb={}
        for k,v in pairs(rewardTb) do
            table.insert(nameStrTb,v.name.." x"..FormatNumber(v.num))
        end
        local nameLb=GetTTFLabel(table.concat(nameStrTb, ", "),fontSize)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setColor(G_ColorServerLocalBlue)
        nameLb:setPosition(ccp(10,backSprie:getContentSize().height-nameLb:getContentSize().height/2-7))
        backSprie:addChild(nameLb)

        local limitLb=GetTTFLabel("("..num.."/"..maxNum..")",fontSize)
        limitLb:setAnchorPoint(ccp(0,0.5))
        limitLb:setPosition(ccp(10+nameLb:getContentSize().width+5,nameLb:getPositionY()))
        backSprie:addChild(limitLb)

        local award=rewardTb[1]
        local iconSize=100
        local icon=G_getItemIcon(award,iconSize,false,self.layerNum)
        if icon then
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(10,self.cellHeght/2-10))
            backSprie:addChild(icon)
        end

        local descLb=GetTTFLabelWrap(getlocal(rewardTb[1].desc),fontSize-3,CCSizeMake(G_VisibleSizeWidth-335,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(ccp(130,self.cellHeght/2+40))
        backSprie:addChild(descLb)

        -- 积分图标
        local pointSp = CCSprite:createWithSpriteFrameName("swl_reward_point.png")
        pointSp:setAnchorPoint(ccp(0.5,0.5))
        pointSp:setPosition(ccp(G_VisibleSizeWidth-170,self.cellHeght*2/3-3))
        backSprie:addChild(pointSp)

        local priceLb=GetTTFLabel(price,fontSize)
        priceLb:setAnchorPoint(ccp(0,0.5))
        priceLb:setPosition(ccp(pointSp:getPositionX()+pointSp:getContentSize().width/2+3,self.cellHeght*2/3))
        if(serverWarLocalVoApi:getPoint()<price)then
            priceLb:setColor(G_ColorRed)
        else
            priceLb:setColor(G_ColorYellowPro)
        end
        backSprie:addChild(priceLb)

        local function onClick(tag,object)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                -- 天梯科技处理
				if warTechID then
					local canBuy = warTechVoApi:checkCanBuy(warTechID)
					if canBuy == false then
						do return end
					end
				end
                local showList=serverWarLocalVoApi:getShopList()
                local shopVo=showList[idx+1]
                local id=shopVo.id
                local num=shopVo.num or 0
                if(num>=maxNum)then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_buy_num_full"),30)
                    do return end
                end
                if(serverWarLocalVoApi:getPoint()<price)then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_point_not_enough"),30)
                    do return end
                end
                self:buyItem(shopVo)
            end
        end
        local buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,nil,getlocal("code_gift"),25)
        buyItem:setTag(idx+1)
        buyItem:setScale(0.8)
        if(num>=maxNum)then
            buyItem:setEnabled(false)
        end
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,self.cellHeght/4+5))
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(buyBtn)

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

function serverWarLocalRewardTab2:buyItem(shopVo)
    local id=shopVo.id
    local num=shopVo.num
    local shopItems=serverWarLocalVoApi:getShopItems()
    local cfg=shopItems[id]
    local rewardTb=FormatItem(cfg.reward)
    local price=cfg.price
    local maxNum=cfg.buynum

    if (num<maxNum) and (serverWarLocalVoApi:getPoint()>=price) then
        local function callback()
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            if self.parent and self.parent.doUserHandler then
                self.parent:doUserHandler()
            end
            self:tick()
        end
        serverWarLocalVoApi:buyItem(id,callback)
    end
end

function serverWarLocalRewardTab2:doUserHandler()

end

function serverWarLocalRewardTab2:tick()
    if self and self.myFeatLb then
        self.myFeatLb:setString(serverWarLocalVoApi:getPoint())
    end
    if self.descLb then
        local endTime=serverWarLocalVoApi.endTime
        local cdTime=endTime-base.serverTime
        if cdTime<0 then
            cdTime=0
        end
        local str=getlocal("serverWarLocal_shop_desc",{G_getTimeStr(cdTime)})
        self.descLb:setString(str)
    end
end

function serverWarLocalRewardTab2:refresh()

end

function serverWarLocalRewardTab2:dispose()
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.cellHeght=nil
    self.hSpace=nil
    self.maskSp=nil
    self.descLb=nil
    self.myFeatLb=nil
end






