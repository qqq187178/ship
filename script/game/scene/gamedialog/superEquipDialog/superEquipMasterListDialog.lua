--装备大师面板
superEquipMasterListDialog=commonDialog:new()

function superEquipMasterListDialog:new()
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.showMasterList = nil
    return nc
end

--设置或修改每个Tab页签
function superEquipMasterListDialog:resetTab()
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 105))
  self.panelLineBg:setAnchorPoint(ccp(0,0))
  self.panelLineBg:setPosition(ccp(10,20))
end

--设置对话框里的tableView
function superEquipMasterListDialog:initTableView()
    self.showMasterList = superEquipVoApi:getSEMasterList()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-130),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,30))
    self.bgLayer:addChild(self.tv)

    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function superEquipMasterListDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
      if self.showMasterList then
       return SizeOfTable(self.showMasterList)
      end
      return 0
   elseif fn=="tableCellSizeForIndex" then 
       return  CCSizeMake(self.bgLayer:getContentSize().width-40,160)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function cellClick(hd,fn,idx)
        end

        local hei =150
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",capInSet,cellClick)
        backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, hei))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition(ccp(0,10))
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)
       
        local masterId = self.showMasterList[idx+1].id
        local masterVo = superEquipVoApi:getSEMasterData(masterId)
        if masterVo then
          local masterPic = "blueBg.png"
          local masterName = masterVo:getName()
          local masterStrong = masterVo:getSEMasterStrong()
          local isBattle = masterVo:checkIfBattled()
          if isBattle == true then
            masterName= masterName.."("..getlocal("superEquip_battle")..")"
          end

          local mIcon=CCSprite:createWithSpriteFrameName(masterPic)
          mIcon:setAnchorPoint(ccp(0,0.5))
          mIcon:setPosition(ccp(10,hei/2))
          backSprie:addChild(mIcon)

          local pic = masterVo:getIconPic()
          local equipIcon = CCSprite:createWithSpriteFrameName(pic)
          equipIcon:setAnchorPoint(ccp(0.5,0.5))
          equipIcon:setPosition(getCenterPoint(mIcon))
          equipIcon:setScale(mIcon:getContentSize().width/equipIcon:getContentSize().width)
          mIcon:addChild(equipIcon)

          local colorTb = masterVo:getPosEquipColorTb()
          if colorTb then
            local max = superEquipVoApi:getSEMasterMaxPos()
            local oneSpace = 17
            local startX = mIcon:getContentSize().width/2 - (oneSpace * max)/2
            for i=1,max do
              local equipColor = colorTb[i] or 0 --当前位置装配的装备的品质，如果没有就灰化
              local cIcon=CCSprite:createWithSpriteFrameName("seMaster_posColor_"..equipColor..".png")
              cIcon:setAnchorPoint(ccp(0.5,0))
              cIcon:setPosition(ccp(startX + oneSpace/2,-5))
              mIcon:addChild(cIcon)
              startX = startX + oneSpace
            end
          end

          local nameLb=GetTTFLabelWrap(masterName,G_t4,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
          nameLb:setAnchorPoint(ccp(0,0.5))
          nameLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width+15,hei/2 + 40))
          backSprie:addChild(nameLb)
          if isBattle == true then
            nameLb:setColor(G_ColorRed)
          end

          local strongLb=GetTTFLabelWrap(getlocal("superEquip_infoStrong",{masterStrong}),G_t4,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
          strongLb:setAnchorPoint(ccp(0,0.5))
          strongLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width+15,hei/2 - 40))
          backSprie:addChild(strongLb)

          local function viewMaster(tag,object)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              if G_checkClickEnable()==false then
                do return end
              else
                base.setWaitTime=G_getCurDeviceMillTime()
              end
              PlayEffect(audioCfg.mouseClick)
              superEquipVoApi:showEquipMasterDialog(self.layerNum+1,self,tag)
              -- 引导下一步
              if(otherGuideMgr and otherGuideMgr.isGuiding)then
                  otherGuideMgr:toNextStep()
              end
            end
          end
          local viewItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",viewMaster,idx+1,getlocal("allianceWar_enter"),G_t8)
          viewItem:setAnchorPoint(ccp(1,0.5))
          local viewBtn=CCMenu:createWithItem(viewItem)
          viewBtn:setTouchPriority(-(self.layerNum-1)*20-2)
          viewBtn:setPosition(ccp(backSprie:getContentSize().width-10,hei/2))
          backSprie:addChild(viewBtn)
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

function superEquipMasterListDialog:updateList()
  self.showMasterList = superEquipVoApi:getSEMasterList()
  if self.tv then
    self.tv:reloadData()
  end
end


--用户处理特殊需求,没有可以不写此方法
function superEquipMasterListDialog:doUserHandler()

end

function superEquipMasterListDialog:tick()
end

function superEquipMasterListDialog:dispose()
    self.showMasterList = nil
    self=nil
end




