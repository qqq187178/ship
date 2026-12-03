acAliencampsiteTab2=commonDialog:new()

function acAliencampsiteTab2:new(gotoHandler)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.gotoHandler=gotoHandler
    return nc
end 

function acAliencampsiteTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acAliencampsiteTab2:updateUI()
    local acVo = acAliencampsiteVoApi:getAcVo()
    if acVo and self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acAliencampsiteTab2:initTableView()
  local function callBack(...)
    return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight - 230),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(30,65))
  self.tv:setMaxDisToBottomOrTop(120)
  self.bgLayer:addChild(self.tv)

  local tipsLb=GetTTFLabel(getlocal("ac_aliencampsite_tab2_desc"),25)
  tipsLb:setAnchorPoint(ccp(0.5,0))
  tipsLb:setPosition(G_VisibleSizeWidth*0.5,35)
  tipsLb:setColor(G_ColorYellowPro)
  self.bgLayer:addChild(tipsLb)

   local capInSet = CCRect(20, 20, 10, 10);
   local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,function()end)
   topforbidSp:setTouchPriority(-(self.layerNum-1)*20-5)
   topforbidSp:setContentSize(CCSize(200,80))
   topforbidSp:setAnchorPoint(ccp(1,0))
   topforbidSp:setOpacity(0)
   topforbidSp:setPosition(ccp(G_VisibleSizeWidth,G_VisibleSizeHeight-160))
   self.bgLayer:addChild(topforbidSp)
end

function acAliencampsiteTab2:eventHandler(handler,fn,idx,cel)
  self.cellHeght = 150
  local acVo=acAliencampsiteVoApi:getAcVo()
  local taskList=acVo:getTaskInfo()
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(taskList)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght-5))
    backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local cfg=taskList[idx+1]
    local award = FormatItem(cfg.reward)

    local cmSize=25
    if G_isLongLanguage()==true then
      cmSize=20
    end
    local titleLb=GetTTFLabel(self:getTaskTitle(cfg),cmSize)
    titleLb:setAnchorPoint(ccp(0, 1))
    titleLb:setPosition(ccp(10, self.cellHeght-15))
    -- titleLb:setColor(G_ColorYellowPro)
    backSprie:addChild(titleLb)

    -- local proLb=GetTTFLabel(getlocal("ac_Aliencampsite_tab2_progress"),22)
    -- proLb:setAnchorPoint(ccp(1, 0))
    -- proLb:setPosition(ccp(backSprie:getContentSize().width-80, 75))
    -- backSprie:addChild(proLb)

    -- for i=1,cfg.maxPro do
    --   local picName="acCM_mouse_t1.png"
    --   if i<=cfg.curPro then
    --       picName="acCM_mouse_t2.png"
    --   end
    --   local picSp=CCSprite:createWithSpriteFrameName(picName)
    --   backSprie:addChild(picSp)
    --   picSp:setAnchorPoint(ccp(0,0))
    --   picSp:setPosition(ccp(proLb:getPositionX()+5+(i-1)*(picSp:getContentSize().width+2),proLb:getPositionY()+6))
    -- end

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    for k,v in pairs(award) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v,80,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0.5))
      icon:setPosition(10+(k-1)*90,self.cellHeght*0.5-20)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setTag(88)
      numLb:setScale(1/iconScale)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
      -- G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88)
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
        end

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
              G_dadian2("ac_yxyd_v2_task_"..cfg.index,1)

                local award = FormatItem(sData.data.reward,true)
                for k,v in pairs(award) do
                  if v.type=="h" then
                     heroVoApi:addSoul(v.key,v.num)
                  else
                     G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                  end
                end
                G_showRewardTip(award,true)
                local function realSwitchSubTab(fn,data)
                  local ret,sData=base:checkServerData(data)
                  if ret==true and sData.data.aliencampsite then
                      acAliencampsiteVoApi:updata(sData.data.aliencampsite)   
                      self:updateUI()
                  end
                end
                socketHelper:aliencampsite_pillagerefresh(realSwitchSubTab)
            end
        end
        local acVo=acAliencampsiteVoApi:getAcVo()
        local cfg=acVo.taskList[tag]
        socketHelper:aliencampsite_campsitetask(cfg.index,realSwitchSubTab)
    end

    local function gotoFun(tag,object)
        self.gotoHandler()
    end

    local function clkHandler(tag,object)
      local cfg=acVo:getTaskInfo()[tag]
      if cfg.state==0 then
          gotoFun(tag,object)
      elseif cfg.state==1 then
          onClick(tag,object)
      end
    end

    local buyItem
    if cfg.state==1 then
        buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",clkHandler,idx+1,getlocal("superEquipLimit_tab1_drawBtn"),25)
        buyItem:setScale(0.8)
    else
        local btnStr=""
        if cfg.state==0 then
            btnStr=getlocal("activity_heartOfIron_goto")
        elseif cfg.state==2 then
            btnStr=getlocal("activity_wanshengjiedazuozhan_complete")
        end
        buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",clkHandler,idx+1,btnStr,25)
        buyItem:setScale(0.8)
    end

    buyItem:setAnchorPoint(ccp(0.5,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,15))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    if cfg.state==2 then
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

function acAliencampsiteTab2:getTaskTitle(cfg)
    local vo=acAliencampsiteVoApi:getAcVo()
    local curNum=cfg.curNum
    local maxNum=cfg.maxNum
    if curNum>maxNum then
      curNum=maxNum
    end
    if vo.cfg>2 then
        return getlocal("ac_aliencampsite_tab2_task_"..cfg.type.."_v2",{curNum,maxNum})
    else
        return getlocal("ac_aliencampsite_tab2_task_"..cfg.type,{curNum,maxNum})
    end
end

function acAliencampsiteTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
