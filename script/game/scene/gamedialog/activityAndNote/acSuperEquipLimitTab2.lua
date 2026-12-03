acSuperEquipLimitTab2=commonDialog:new()

function acSuperEquipLimitTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acSuperEquipLimitTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acSuperEquipLimitTab2:updateUI()
  if self.parent.bkg then
    self.parent.bkg:setVisible(false)
  end
    local acVo = acSuperEquipLimitVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
          local num = acSuperEquipLimitVoApi:getSp()
          self.haveLb:setString(getlocal("superEquipLimit_tab2_haveNum",{num}))
          self.haveIcon:setPosition(ccp(self.haveLb:getPositionX()+self.haveLb:getContentSize().width*0.5+2,self.haveLb:getPositionY()))
        end
    end
end

function acSuperEquipLimitTab2:initTableView()
  
  local function callBack(...)
    return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,self.bgLayer:getContentSize().height-390),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(10,20))
  self.tv:setMaxDisToBottomOrTop(120)
  self.bgLayer:addChild(self.tv)

  local haveLb=GetTTFLabel("",25)
  haveLb:setAnchorPoint(ccp(0.5,0.5))
  haveLb:setPosition(ccp(G_VisibleSizeWidth*0.5, G_SH-340))
  self.bgLayer:addChild(haveLb)
  self.haveLb = haveLb

    local goldSp = CCSprite:createWithSpriteFrameName("acSELimit_icon.png")
    goldSp:setScale(0.3)
    goldSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(goldSp)
    self.haveIcon = goldSp
end

function acSuperEquipLimitTab2:eventHandler(handler,fn,idx,cel)
  local cfg = acSuperEquipLimitVoApi:getExchage()
  self.cellHeght = 150
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(cfg)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    -- if idx == 5 then
    --   return cell
    -- end
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acSuperEquipLimit_cell.png",CCRect(25, 25, 5, 5),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,self.cellHeght-10))
    backSprie:setPosition(ccp((G_VisibleSizeWidth-20)/2,self.cellHeght/2))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local data = cfg[idx+1]
    local award = FormatItem(data.reward)[1]

    local maxBuyNum = data.maxLimit
    local dataId = data.id
    local nameStr = award.name
    local curBuyNum = acSuperEquipLimitVoApi:getExchageCurDrawNumTab1ById(dataId)
    local price = data.price.sp_s1

    local equipCfg = superEquipVoApi:getEquipCfgById(award.key)
    if equipCfg and equipCfg.lv then
        if equipCfg.lv>0 then
            nameStr = nameStr.."+"..equipCfg.lv
        end
    end

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fontSize = 18
    end
    local nameLb=GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    nameLb:setAnchorPoint(ccp(0,0.5))
    nameLb:setColor(G_ColorGreen)
    nameLb:setPosition(ccp(140,self.cellHeght/2+35))
    backSprie:addChild(nameLb)

    local exchangeNum = maxBuyNum-curBuyNum
    if exchangeNum < 0 then
        exchangeNum = 0
    end
    local limitLb=GetTTFLabel(getlocal("activity_nationalDay_exchange_1",{exchangeNum}),fontSize)
    limitLb:setAnchorPoint(ccp(0,0.5))
    limitLb:setPosition(ccp(nameLb:getPositionX(),self.cellHeght/2-35))
    backSprie:addChild(limitLb)

    local function showEquip(id)
        require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
        local smallDialog=superEquipInfoDialog:new()
        smallDialog:init(self.layerNum+ 1,id,4)
    end

    local icon,iconScale
    -- if award.type and award.type=="se2" then
    --     icon,iconScale=G_getItemIcon(award,100,false,self.layerNum,showEquip,nil,nil,nil,award.key)
    -- else
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    icon,iconScale=G_getItemIcon(award,100,true,self.layerNum,checkTvScroll)
    -- end
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0,0.5))
    icon:setPosition(30,self.cellHeght*0.5)
    backSprie:addChild(icon)
    local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setPosition(icon:getContentSize().width-5,5)
    icon:addChild(numLb)

    local priceLb=GetTTFLabel(price,25)
    priceLb:setPosition(ccp(G_VisibleSizeWidth-150,self.cellHeght/2+30))
    backSprie:addChild(priceLb)

    local goldSp = CCSprite:createWithSpriteFrameName("acSELimit_icon.png")
    goldSp:setScale(0.3)
    goldSp:setAnchorPoint(ccp(0,0.5))
    goldSp:setPosition(ccp(priceLb:getContentSize().width+2,priceLb:getContentSize().height/2))
    priceLb:addChild(goldSp)

    local posX = backSprie:getContentSize().width-120
    local poxY=self.cellHeght/2+20
    local scale = 0.3
    local x=1

    local hasNum = acSuperEquipLimitVoApi:getSp()
    if hasNum<price then
      priceLb:setColor(G_ColorRed)
    else
      priceLb:setColor(G_ColorWhite)
    end

    local function onClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
            local curBuyNum = acSuperEquipLimitVoApi:getExchageCurDrawNumTab1ById(tag)
            local cfg = acSuperEquipLimitVoApi:getExchage()
            local maxBuyNum = cfg[tag].maxLimit
            if(curBuyNum<maxBuyNum)then
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData.data and sData.data.limitsequip then
                            acSuperEquipLimitVoApi:updata(sData.data.limitsequip)
                        end

                        local cfg = cfg[tag].reward
                        if cfg then
                            local award=FormatItem(cfg,true)[1]
                            local equipCfg = superEquipVoApi:getEquipCfgById(award.key)
                            local ns=""
                            if equipCfg and equipCfg.lv then
                                if equipCfg.lv>0 then
                                    ns = award.name.."+"..equipCfg.lv
                                    award.name = ns
                                end
                            end

                            G_addPlayerAward(award.type, award.key, award.id,tonumber(award.num))
                            G_showRewardTip({award},true)
                            self:updateUI()
                        end
                    end
                end
                socketHelper:limitsequip(3,1,tag,onRequestEnd)
            end
        end
    end
    local buyItem = GetButtonItem("newUI_btn3.png","newUI_btn3.png","newUI_btn3.png",onClick,idx+1,getlocal("code_gift"),25)
    buyItem:setScale(0.8)
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,self.cellHeght/4+20))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    if exchangeNum<1 or hasNum<price then
      buyItem:setEnabled(false)
    else
      buyItem:setEnabled(true)
    end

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

function acSuperEquipLimitTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
