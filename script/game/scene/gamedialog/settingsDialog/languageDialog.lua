languageDialog=newSmallDialog:new()

function languageDialog:new(tankTb)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.lanTb={}
    nc.chooseLan=nil;
    nc.tv=nil

	return nc
end

function languageDialog:disposeOther()

end

function languageDialog:initContent()

    self.tabLan={}
    local platLanTb=platCfg.platCfgLanType[G_curPlatName()]
    if platLanTb~=nil then
        for k,v in pairs(platLanTb) do
            table.insert(self.tabLan,k)
            -- self.tabLan[k]=k
        end
    end

    self.chooseLan=CCUserDefault:sharedUserDefault():getStringForKey(G_local_curLanguage)
    local tvY, tvH = 120, self.dialogHeight - 230
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(120)



    local function use()
        PlayEffect(audioCfg.mouseClick)
        CCUserDefault:sharedUserDefault():setStringForKey(G_local_curLanguage,self.chooseLan)
        CCUserDefault:sharedUserDefault():flush()
        base:changeServer()
        self:close()
    end
    -- self.menuItemUse = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",use,nil,getlocal("choice_language_apply"),25);
    self.menuItemUse = GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",use,nil,getlocal("choice_language_apply"),25);

    local useBtn = CCMenu:createWithItem(self.menuItemUse)
    useBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    useBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2,65))
    self.bgLayer:addChild(useBtn,3)
    self.menuItemUse:setEnabled(false);

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end

function languageDialog:eventHandler(handler,fn,idx,cel)
    local cellWidth = self.dialogWidth
    if fn=="numberOfCellsInTableView" then
        local num=0
        if self.tabLan then
            num=SizeOfTable(self.tabLan)
        end
        return num
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(cellWidth,100)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local country=""
        local name=""
        if self.tabLan and self.tabLan[idx+1] then
            country=self.tabLan[idx+1]
            name=platCfg.platCfgLanDesc[country]
        end
        
        local cellHeight=100
        local rect = CCRect(0, 0, 50, 50)
        local capInSet = CCRect(20, 20, 10, 10)
        local function cellClick(hd,fn,idx1)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end

                if self.tabLan and self.chooseLan~=self.tabLan[idx1+1] then
                    self.chooseLan=self.tabLan[idx1+1]
                    local recordPoint = self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)

                    local curSelLan=CCUserDefault:sharedUserDefault():getStringForKey(G_local_curLanguage)
                    if self.chooseLan==curSelLan then
                        self.menuItemUse:setEnabled(false)
                    else
                        self.menuItemUse:setEnabled(true)
                    end 
                end
                
            end
        end  

        local backSprie
        if self.chooseLan==country then
            backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBgSelect.png",CCRect(20, 20, 10, 10),cellClick)
        else
            -- backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBg.png",CCRect(20, 20, 10, 10),cellClick)
            backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
        end
        backSprie:setContentSize(CCSizeMake(cellWidth-20, cellHeight-10))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0,0.5))
        backSprie:setPosition(ccp(10,cellHeight/2))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:setTag(idx)
        cell:addChild(backSprie)

        local checkBg = CCSprite:createWithSpriteFrameName("BtnCheckBg.png")
        checkBg:setAnchorPoint(ccp(1,0.5))
        checkBg:setPosition(ccp(backSprie:getContentSize().width-20,backSprie:getContentSize().height/2))
        backSprie:addChild(checkBg,1)

        if self.chooseLan==country then
            local checkIcon = CCSprite:createWithSpriteFrameName("BtnCheck.png")
            --checkIcon:setAnchorPoint(ccp(0,0.5))
            checkIcon:setPosition(getCenterPoint(checkBg))
            checkBg:addChild(checkIcon,1)
        end

        local countryLabel=GetTTFLabel(name,28)
        countryLabel:setAnchorPoint(ccp(0,0.5))
        countryLabel:setPosition(ccp(15,backSprie:getContentSize().height/2))
        backSprie:addChild(countryLabel,1)
        countryLabel:setColor(G_ColorGreen)
    
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    end
end


function languageDialog:disposeOther()
    self.menuItemUse=nil
    self.lanTb={}
    self.chooseLan=nil
end
