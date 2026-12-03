alienWeaponBagTab3={}

function alienWeaponBagTab3:new(wID)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.propList = nil

    self.tv = nil
    self.costPropOwnNumLb = nil

    return nc
end

function alienWeaponBagTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

--设置对话框里的tableView
function alienWeaponBagTab3:initTableView()
    self.propList=alienWeaponVoApi:getShopListCfg()

    local haveLb=GetTTFLabel(getlocal("resourceOwned"),G_t4)
    haveLb:setAnchorPoint(ccp(0,0.5))
    haveLb:setPosition(ccp(40,60))
    self.bgLayer:addChild(haveLb)
    -- haveLb:setColor(G_ColorBlue)

    
    local costPropIconSize = 60
    local costPropIcon = CCSprite:createWithSpriteFrameName("alienWeapon_y1.png")
    costPropIcon:setScale(costPropIconSize/costPropIcon:getContentSize().width)
    -- costPropIcon:setAnchorPoint(ccp(0,0.5))
    costPropIcon:setPosition(ccp(haveLb:getPositionX() + haveLb:getContentSize().width + costPropIconSize/2,haveLb:getPositionY()))
    self.bgLayer:addChild(costPropIcon)
 
    self.costPropOwnNumLb = GetTTFLabel(alienWeaponVoApi:getWeaponResource(),G_t11)
    self.costPropOwnNumLb:setAnchorPoint(ccp(0,0.5))
    self.costPropOwnNumLb:setPosition(ccp(costPropIcon:getPositionX() + costPropIconSize/2,haveLb:getPositionY()))
    self.bgLayer:addChild(self.costPropOwnNumLb)
    -- self.costPropOwnNumLb:setColor(G_ColorBlue)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-270),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,100))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp:setScale((self.bgLayer:getContentSize().width - 40)/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,100))
    self.bgLayer:addChild(lineSp)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienWeaponBagTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.propList)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bgLayer:getContentSize().width-40,200)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local pID = self.propList[idx + 1]
        if pID then
            print("~~~~~~~~~~pID: ",pID)
            local rect = CCRect(0, 0, 50, 50);
            local capInSet = CCRect(20, 20, 10, 10);
            local function cellClick(hd,fn,idx)
            end
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
            backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, 190))
            backSprie:ignoreAnchorPointForPosition(false);
            backSprie:setAnchorPoint(ccp(0,0));
            backSprie:setTag(1000+idx)
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(backSprie,1)
            local propCfg = alienWeaponVoApi:getShopCfgById(pID)
            if propCfg then
                local reward = FormatItem(propCfg.reward)[1]
                if reward then
                    local pIcon=G_getItemIcon(reward,100)--CCSprite:createWithSpriteFrameName("IconLevel.png")
                    pIcon:setAnchorPoint(ccp(0.5,0.5))
                    pIcon:setPosition(ccp(60,backSprie:getContentSize().height/2+20))
                    backSprie:addChild(pIcon)

                    local nameLb=GetTTFLabelWrap(reward.name,G_getLS(G_t4,20),CCSizeMake(self.bgLayer:getContentSize().width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    nameLb:setAnchorPoint(ccp(0,1))
                    nameLb:setPosition(ccp(pIcon:getPositionX()+pIcon:getContentSize().width/2+15,pIcon:getPositionY()+60))
                    backSprie:addChild(nameLb)
                    -- nameLb:setColor(G_ColorBlue)


                    local descLb=GetTTFLabelWrap(getlocal(reward.desc),G_getLS(G_t6,20),CCSizeMake(self.bgLayer:getContentSize().width-350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    descLb:setAnchorPoint(ccp(0,0.5))
                    descLb:setPosition(ccp(pIcon:getPositionX()+pIcon:getContentSize().width/2+15,pIcon:getPositionY()-35))
                    backSprie:addChild(descLb)

                    local costPropNum = alienWeaponVoApi:getWeaponResource()
                    local costNeed = propCfg.price["y1"]
                    local function onExchange()
                        -- 0604添加tv拖动判断
                        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            local function sureExchange()
                                if alienWeaponVoApi:getWeaponResource() >= costNeed then
                                    local function afterExchange()
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_exchangeSuccess"),30)
                                    end
                                    alienWeaponVoApi:exchangeProp(pID,afterExchange)
                                end
                            end
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureExchange,getlocal("dialog_title_prompt"),getlocal("alienWeapon_bagExchange",{costNeed,getlocal("alienWeapon_y1"),reward.name}),nil,self.layerNum+1)
                        end
                    end
                    local exchangeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onExchange,nil,getlocal("activity_loversDay_tab2"),25)
                    exchangeItem:setAnchorPoint(ccp(0.5,1))
                    exchangeItem:setEnabled(true)
                    local exchangeBtn=CCMenu:createWithItem(exchangeItem)
                    exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
                    exchangeBtn:setPosition(ccp(backSprie:getContentSize().width-80,backSprie:getContentSize().height/2 - 10))
                    backSprie:addChild(exchangeBtn)
                    
                    local costPropIconSize = 60
                    local costPropIcon = CCSprite:createWithSpriteFrameName("alienWeapon_y1.png")
                    costPropIcon:setScale(costPropIconSize/costPropIcon:getContentSize().width)
                    -- costPropIcon:setAnchorPoint(ccp(1,0.5))
                    costPropIcon:setPosition(ccp(exchangeBtn:getPositionX()- costPropIconSize/2,exchangeBtn:getPositionY()+30))
                    backSprie:addChild(costPropIcon)


                    local costNumLb = GetTTFLabelWrap(costNeed,G_t11,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    costNumLb:setAnchorPoint(ccp(0,0.5))
                    costNumLb:setPosition(ccp(exchangeBtn:getPositionX(),exchangeBtn:getPositionY() + 30))
                    backSprie:addChild(costNumLb)
                    if costPropNum < costNeed then
                        exchangeItem:setEnabled(false)
                    end
                end
            end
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

function alienWeaponBagTab3:refresh()
    if self then
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
    self.costPropOwnNumLb:setString(alienWeaponVoApi:getWeaponResource())
end

function alienWeaponBagTab3:dispose()
    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.propList = nil

    self.tv = nil
    self.costPropOwnNumLb = nil
end




