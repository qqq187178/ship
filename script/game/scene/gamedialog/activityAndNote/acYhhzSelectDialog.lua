acYhhzSelectDialog = smallDialog:new()

function acYhhzSelectDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.heroIconTb = {}
    return nc
end

function acYhhzSelectDialog:init(layerNum,callback,cfg)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback
    self.cfg=cfg
    self.six=1

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, G_getLS(660,700))

    local rdTb=FormatItem(cfg.r,true,true)
    if rdTb[1].eType~="mw" or rdTb[1].eType~="mf" then
        self.bgSize = CCSizeMake(580, 500)
    end

    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_ryml_lb17"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    self.tvH=self.bgSize.height-50-100
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(visibleSizeWidth,self.bgSize.height-80),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,10)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)


    local function sureFun()
        if callback then
            callback(self.six)
        end
        self:close()
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("confirm"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    btnItem2:setScale(0.8)
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width*0.5,5))
    self.bgLayer:addChild(btn2)
end

function acYhhzSelectDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bgLayer:getContentSize().width,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acYhhzVoApi:getAcVo()
    local cfg=self.cfg
    local rdTb=FormatItem(cfg.r,true,true)

    local posTb={
                    ccp(120,self.tvH-60), ccp(290,self.tvH-60), ccp(460,self.tvH-60), 
                    ccp(120,self.tvH-200), ccp(290,self.tvH-200), ccp(460,self.tvH-200), 
                }
    local function selectHandler(tag)
        self.six=tag
        self:updateUI()
    end
    for k,v in pairs(rdTb) do
        local itemBkg=CCSprite:createWithSpriteFrameName("ac_yhhz_item_bkg.png")
        itemBkg:setAnchorPoint(ccp(0.5,0.5))
        itemBkg:setPosition(posTb[k])
        cell:addChild(itemBkg)

        local item=v
        icon,iconScale=G_getItemIcon(item,100,false,self.layerNum+1,selectHandler,nil,nil,nil,k)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(posTb[k])
        cell:addChild(icon)

        if self.six==k then
            local selSp=CCSprite:createWithSpriteFrameName("ac_yhhz_kuang.png")
            selSp:setAnchorPoint(ccp(0.5,0.5))
            selSp:setScale(1.5)
            selSp:setPosition(posTb[k])
            cell:addChild(selSp,2)
        end
    end

    if rdTb[1].eType~="mw" or rdTb[1].eType~="mf" then
        return cell
    end

    local titleSp=CCSprite:createWithSpriteFrameName("ac_yhhz_title_bkg1.png")
    titleSp:setAnchorPoint(ccp(0.5,1))
    titleSp:setPosition(self.bgSize.width*0.5,self.tvH-280)
    cell:addChild(titleSp)

    local titleLb = GetTTFLabel(getlocal("medal_suit_att"),G_getLS(22,18))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(titleSp:getContentSize().width*0.5,titleSp:getContentSize().height*0.5+5)
    titleSp:addChild(titleLb)

    local suiPianCfg=badgeCfg.fragmentList[ rdTb[1].key ]
    local huizhangCfg=badgeCfg.itemList[ suiPianCfg.metal ]
    local suitId=huizhangCfg.suitType
    if suitId==nil then
        return cell
    end
    local suitCfg=badgeCfg.suitList[ suitId ]
    local ssid1=suitCfg.include[1]
    local ssid2=suitCfg.include[2]
    local ssid3=suitCfg.include[3]

    -- local name=medalVoApi:getMedalSuitName(suitId)
    local name1=medalVoApi:getMedalSuitName(suitId,ssid1)
    local name2=medalVoApi:getMedalSuitName(suitId,ssid2)
    local name3=medalVoApi:getMedalSuitName(suitId,ssid3)
    local desc1=medalVoApi:getMedalSuitDesc(ssid1)
    local desc2=medalVoApi:getMedalSuitDesc(ssid2)
    local desc3=medalVoApi:getMedalSuitDesc(ssid3)

    local sx=20
    local tLb1 = GetTTFLabel(name1,G_getLS(22,18))
    tLb1:setAnchorPoint(ccp(0,1))
    tLb1:setPosition(sx,self.tvH-320)
    tLb1:setColor(G_ColorYellowPro)
    cell:addChild(tLb1)

    local dlb1 = GetTTFLabelWrap(desc1,G_getLS(22,18),CCSizeMake(self.bgSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    dlb1:setAnchorPoint(ccp(0,1))
    dlb1:setPosition(sx,tLb1:getPositionY()-tLb1:getContentSize().height-5)
    dlb1:setColor(ccc3(75,226,125))
    cell:addChild(dlb1) 

    local tLb2 = GetTTFLabel(name2,G_getLS(22,18))
    tLb2:setAnchorPoint(ccp(0,1))
    tLb2:setPosition(sx,dlb1:getPositionY()-dlb1:getContentSize().height-5)
    tLb2:setColor(G_ColorYellowPro)
    cell:addChild(tLb2)

    local dlb2 = GetTTFLabelWrap(desc2,G_getLS(22,18),CCSizeMake(self.bgSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    dlb2:setAnchorPoint(ccp(0,1))
    dlb2:setPosition(sx,tLb2:getPositionY()-tLb2:getContentSize().height-5)
    dlb2:setColor(ccc3(75,226,125))
    cell:addChild(dlb2) 

    local tLb3 = GetTTFLabel(name3,G_getLS(22,18))
    tLb3:setAnchorPoint(ccp(0,1))
    tLb3:setPosition(sx,dlb2:getPositionY()-dlb2:getContentSize().height-5)
    tLb3:setColor(G_ColorYellowPro)
    cell:addChild(tLb3)

    local dlb3 = GetTTFLabelWrap(desc3,G_getLS(22,18),CCSizeMake(self.bgSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    dlb3:setAnchorPoint(ccp(0,1))
    dlb3:setPosition(sx,tLb3:getPositionY()-tLb3:getContentSize().height-5)
    dlb3:setColor(ccc3(75,226,125))
    cell:addChild(dlb3) 

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acYhhzSelectDialog:updateUI()
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end
