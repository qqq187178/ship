alienWeaponBagTab2={}

function alienWeaponBagTab2:new(wID)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.propList = nil

    self.tv = nil

    return nc
end

function alienWeaponBagTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

--设置对话框里的tableView
function alienWeaponBagTab2:initTableView()
    self.propList=alienWeaponVoApi:getPropListCfg()

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-200),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienWeaponBagTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.propList)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bgLayer:getContentSize().width-40,150)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local pID = self.propList[idx + 1]
        if pID then
            local propCfg = alienWeaponVoApi:getPropCfgById(pID)
            if propCfg then
                local ownNum = alienWeaponVoApi:getWeaponPropNumById(pID)
                local rect = CCRect(0, 0, 50, 50);
                local capInSet = CCRect(20, 20, 10, 10);
                local function cellClick(hd,fn,idx)
                end
                local hei =140
                local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
                backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, hei))
                backSprie:ignoreAnchorPointForPosition(false);
                backSprie:setAnchorPoint(ccp(0,0));
                backSprie:setTag(1000+idx)
                backSprie:setIsSallow(false)
                backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(backSprie,1)


                local pIcon=GetBgIcon("alienWeapon_"..pID..".png",nil,"Icon_BG.png",70,80)
                pIcon:setAnchorPoint(ccp(0.5,0.5))
                pIcon:setPosition(ccp(70,backSprie:getContentSize().height/2+20))
                backSprie:addChild(pIcon)

                local nameFontSize = 24
                if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                    nameFontSize = 22
                end
                local nameLb=GetTTFLabelWrap(getlocal("alienWeapon_prop_"..pID),G_t4,CCSizeMake(backSprie:getContentSize().width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0,1))
                nameLb:setPosition(ccp(pIcon:getPositionX()+pIcon:getContentSize().width/2+15,pIcon:getPositionY()+40))
                backSprie:addChild(nameLb)
                -- nameLb:setColor(G_ColorYellowPro)


                local descLb=GetTTFLabelWrap(getlocal("alienWeapon_propDesc_"..pID),G_t6,CCSizeMake(backSprie:getContentSize().width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                descLb:setAnchorPoint(ccp(0,0.5))
                descLb:setPosition(ccp(pIcon:getPositionX()+pIcon:getContentSize().width/2+15,pIcon:getPositionY()-30))
                backSprie:addChild(descLb)

                local ownNumLb = GetTTFLabelWrap(getlocal("propOwned")..ownNum,G_t11,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                ownNumLb:setAnchorPoint(ccp(0.5,0.5))
                ownNumLb:setPosition(ccp(pIcon:getPositionX(),30))
                backSprie:addChild(ownNumLb)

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

function alienWeaponBagTab2:refresh()
    if self then
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function alienWeaponBagTab2:dispose()
    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.propList = nil

    self.tv = nil
end



