
superEquipFactoryDialog=commonDialog:new()

function superEquipFactoryDialog:new(layerNum)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    G_ap("boatImage/pressedPkg/accessoryNew/accessoryImage5")--子标题黄色渐变底框+还原箭头
    G_ap("public/allianceDomain/allianceDomainImage2")
    
    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")
    return nc
end

--设置或修改每个Tab页签
function superEquipFactoryDialog:resetTab()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 105))
    self.panelLineBg:setAnchorPoint(ccp(0,0))
    self.panelLineBg:setPosition(ccp(10,20))
end

function superEquipFactoryDialog:initFunctionTb()
  local function callBack1()
      superEquipVoApi:showMainDialog(self.layerNum+1,2)
      if otherGuideMgr:checkGuide(150)==false then
          otherGuideMgr:showGuide(150)
      end
  end

  local function callBack11()
      local td=smallDialog:new()
      local tabStr = {" ",getlocal("superEquip_equip_tip1")," "}
      local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
      sceneGame:addChild(dialog,self.layerNum+1)
  end

  local function callBack2()
      if superEquipVoApi:checkIfMasterIsOpen() == false then
          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{superEquipVoApi:getMasterUnlockLv()}),30)
          do return end
      end
      eventDispatcher:dispatchEvent("guid.superequip.master")
      require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipMasterListDialog"
      local td=superEquipMasterListDialog:new()
      local tbArr={}
      local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("superEquip_master"),true,self.layerNum+1)
      sceneGame:addChild(dialog,self.layerNum + 1)
  end

  local function callBack12()
      local td=smallDialog:new()
      local tabStr = {" ",getlocal("superEquip_master_tip2"),getlocal("superEquip_master_tip1")," "}
      local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
      sceneGame:addChild(dialog,self.layerNum+1)
  end

  local function callBack3()
      allShopVoApi:showAllPropDialog(self.layerNum + 1,"superequip")
  end

  local function callBack13()
      local td=smallDialog:new()
      local tabStr = {" ",getlocal("superEquip_shop_tip1")," "}
      local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
      sceneGame:addChild(dialog,self.layerNum+1)
  end

  local function callBack4()
      require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipRevertDialog"
      local td=superEquipRevertDialog:new()
      local tbArr={}
      local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("superEquip_revert"),true,self.layerNum+1)
      sceneGame:addChild(dialog,self.layerNum + 1)
  end

  local function callBack14()
      local td=smallDialog:new()
      local tabStr = {" ",getlocal("superEquip_revert_tip1")," "}
      local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
      sceneGame:addChild(dialog,self.layerNum+1)
  end

    local function callBack5()
        redEquipVoApi:showTechTreeDialog(self.layerNum + 1)
    end

    local function callBack15()
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("seTechTree_desc1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

  self.functionTb={
    {icon="superEquip_equip.png",nameKey="sample_build_name_103",callBack=callBack1,callBack2=callBack11,flag=1},
  }
  if superEquipVoApi:checkIfMasterCanShow() == true then
    table.insert(self.functionTb,{icon="superEquip_master.png",nameKey="superEquip_master",callBack=callBack2,callBack2=callBack12,flag=2})
  end
  if superEquipVoApi:checkIfShopIsOpen() == true then
     table.insert(self.functionTb,{icon="superEquip_shop.png",nameKey="superEquip_exchangeShop",callBack=callBack3,callBack2=callBack13,flag=3})
  end
  if superEquipVoApi:checkIfRevertIsOpen() == true then
     table.insert(self.functionTb,{icon="superEquip_revert.png",nameKey="superEquip_revert",callBack=callBack4,callBack2=callBack14,flag=4})
  end
    if redEquipVoApi:techTreeIsShow()==true then
        table.insert(self.functionTb,{icon="equipTree_mainIcon.png",nameKey="seTechTree_title",iconBg="blueBg.png",callBack=callBack5,callBack2=callBack15,flag=5})
    end
end

--设置对话框里的tableView
function superEquipFactoryDialog:initTableView()
    base.commonDialogOpened_WeakTb["seFactoryDialog"]=self
    self:initFunctionTb()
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
function superEquipFactoryDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return SizeOfTable(self.functionTb)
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
       backSprie:ignoreAnchorPointForPosition(false);
       backSprie:setAnchorPoint(ccp(0,0))
       backSprie:setPosition(ccp(0,10))
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
       cell:addChild(backSprie,1)

       local mIcon=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
       mIcon:setAnchorPoint(ccp(0,0.5))
       mIcon:setPosition(ccp(10,backSprie:getContentSize().height/2))
       backSprie:addChild(mIcon,2)

        if self.functionTb[idx+1].iconBg then
            local iconBgSp=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].iconBg)
            iconBgSp:setAnchorPoint(ccp(0.5,0.5))
            iconBgSp:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width/2,mIcon:getPositionY()))
            backSprie:addChild(iconBgSp,1)
        end

       local qualityLb=GetTTFLabelWrap(getlocal(self.functionTb[idx+1].nameKey),G_t4,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
       qualityLb:setAnchorPoint(ccp(0,0.5))
       qualityLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width+15,backSprie:getContentSize().height/2))
       backSprie:addChild(qualityLb)

       local function callBack()
          if self.tv:getIsScrolled()==true then
              do
                  return
              end
          end
          self.functionTb[idx+1].callBack2()
       end

       local menuItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",callBack,11,nil,nil)
       local menu = CCMenu:createWithItem(menuItem);
       menu:setPosition(ccp(360,backSprie:getContentSize().height/2));
       menu:setTouchPriority(-(self.layerNum-1)*20-2);
       backSprie:addChild(menu,3);


       local function onSelectAll()
          if self.tv:getIsScrolled()==true then
              do
                  return
              end
          end
          self.functionTb[idx+1].callBack()
       end
       local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectAll,nil,getlocal("allianceWar_enter"),G_t8)
       selectAllItem:setAnchorPoint(ccp(1,0.5))
       local selectAllBtn=CCMenu:createWithItem(selectAllItem);
       selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2);
       selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2))
       backSprie:addChild(selectAllBtn)

       local flag = self.functionTb[idx+1].flag or nil
       if flag == 6 then
          self.tipForHeroEquipLab = CCSprite:createWithSpriteFrameName("IconTip.png")
          self.tipForHeroEquipLab:setAnchorPoint(CCPointMake(1,0.5))
          self.tipForHeroEquipLab:setPosition(ccp(selectAllItem:getContentSize().width+10,selectAllItem:getContentSize().height-10))
          selectAllItem:addChild(self.tipForHeroEquipLab)
          self.tipForHeroEquipLab:setVisible(false)
          
          if base.he==1 then
            local equipOpenLv=base.heroEquipOpenLv or 30
            if playerVoApi:getPlayerLevel()>= equipOpenLv and heroEquipVoApi:checkIfHasFreeLottery() == true then
              self.tipForHeroEquipLab:setVisible(true)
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


--用户处理特殊需求,没有可以不写此方法
function superEquipFactoryDialog:doUserHandler()

end


function superEquipFactoryDialog:tick()
end

function superEquipFactoryDialog:dispose()
    G_rp("boatImage/pressedPkg/accessoryNew/accessoryImage5")

    G_rp("public/allianceDomain/allianceDomainImage2")

    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
    
    base.commonDialogOpened_WeakTb["seFactoryDialog"]=nil

    self=nil
end




