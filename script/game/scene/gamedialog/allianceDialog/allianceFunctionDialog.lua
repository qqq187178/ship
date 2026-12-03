require "luascript/script/game/scene/gamedialog/allianceDialog/allianceEventDialog"
require "luascript/script/game/scene/gamedialog/allianceDialog/allianceHelpDialog"

allianceFunctionDialog={}

function allianceFunctionDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.layerNum=layerNum
    self.cellHeight=160
    if G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="in" then
      self.cellHeight =200
    end
    
    return nc
end

--设置或修改每个Tab页签
function allianceFunctionDialog:init(layerNum)
  self.layerNum=layerNum
  self.bgLayer=CCLayer:create();
    
  -- local rect = CCRect(0, 0, 50, 50);
  -- local capInSet = CCRect(20, 20, 10, 10);
  -- local function click(hd,fn,idx)
  -- end
  -- self.tvBg =LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",capInSet,click)
  -- self.tvBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50,G_VisibleSize.height-190))
  -- self.tvBg:ignoreAnchorPointForPosition(false)
  -- self.tvBg:setAnchorPoint(ccp(0.5,0))
  -- self.tvBg:setPosition(ccp(G_VisibleSizeWidth/2,30))
  -- self.bgLayer:addChild(self.tvBg)
  self:initTabLayer(0);
  return self.bgLayer      

end

function allianceFunctionDialog:initTabLayer()
    self:initTableView()
end

function allianceFunctionDialog:initFunctionTb()
  local function callBack1()
      if base.ifAllianceShopOpen==0 then

        do
          return
        end
      end
      allianceShopVoApi:showShopDialog(self.layerNum+1)
  end 

  local function callBack2()
      require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSkillDialog"
      local td=allianceSkillDialog:new(self.layerNum+1)
      local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_technology"),true,self.layerNum+1)
      sceneGame:addChild(dialog,self.layerNum+1)
  end 

  local function callBack3()
      require "luascript/script/game/scene/gamedialog/allianceDialog/allianceFuDialog"
      local td=allianceFuDialog:new(self.layerNum+1)
      local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_duplicate"),true,self.layerNum+1)
      sceneGame:addChild(dialog,self.layerNum+1)
  end 

  local function callBack4()
      local td=allianceEventDialog:new(self.layerNum+1)
      local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_scene_event_title"),true,self.layerNum+1)
      sceneGame:addChild(dialog,self.layerNum+1)
  end 

  local function callBack6()
      local td = allianceHelpDialog:new(self.layerNum+1)
      local tbArr={getlocal("alliance_help_tab1"),getlocal("alliance_help_tab2"),getlocal("alliance_help_tab3")}
      local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0,0,400,350),CCRect(168,86,10,10),tbArr,nil,nil,getlocal("alliance_help"),true,self.layerNum+1)
      sceneGame:addChild(dialog,self.layerNum+1)
  end

  local function callBack7()
        rebelVoApi:showMainDialog(self.layerNum+1)
  end
  self.functionTb={
  {icon="Icon_novicePacks.png",nameKey="allianceShop",descKey="alliance_function_desc1",callBack=callBack1},
  {icon="Icon_ke_yan_zhong_xin.png",nameKey="alliance_technology",descKey="alliance_function_desc2",callBack=callBack2},
  {icon="mainBtnCheckpoint_Down.png",nameKey="alliance_duplicate",descKey="alliance_function_desc3",callBack=callBack3},
  }
  if base.allianceHelpSwitch==1 then
      local hData={icon="IconHelp.png",nameKey="alliance_help",descKey="alliance_function_desc6",callBack=callBack6}
      table.insert(self.functionTb,hData)
  end
  
  if base.isRebelOpen==1 then
    local iconName="rebelPic.png"
        if G_getBHVersion()==2 then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banhao_change.plist")
            iconName = "rebelPic_banhao.png"
        end
      local rebData={icon=iconName,nameKey="alliance_rebel_detail",descKey="alliance_function_desc7",callBack=callBack7}
      table.insert(self.functionTb,rebData)
  end

  local eventData = {icon="Icon_warn.png",nameKey="alliance_scene_event_title",descKey="alliance_function_desc4",callBack=callBack4}
  table.insert(self.functionTb,eventData)


  
  if base.isAllianceSkillSwitch==0 then
     for k,v in pairs(self.functionTb) do
      if v.nameKey=="alliance_technology" then
          table.remove(self.functionTb,k)
      end
    end
  end

  if base.ifAllianceShopOpen==0 then
    for k,v in pairs(self.functionTb) do
      if v.nameKey=="allianceShop" then
          table.remove(self.functionTb,k)
      end
    end
  end
  if base.isAllianceFubenSwitch==0 then
    for k,v in pairs(self.functionTb) do
      if v.nameKey=="alliance_duplicate" then
          table.remove(self.functionTb,k)
      end
    end
  end
  

end

--设置对话框里的tableView
function allianceFunctionDialog:initTableView()
    self:initFunctionTb()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-25-165),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv)

    self.tv:setMaxDisToBottomOrTop(120)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function allianceFunctionDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return SizeOfTable(self.functionTb)
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize
       tmpSize=CCSizeMake(400,self.cellHeight)
         
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
       local rect = CCRect(0, 0, 50, 50);
       local capInSet = CCRect(20, 20, 10, 10);
       local function cellClick(hd,fn,idx)
           --return self:cellClick(idx)
       end
       
       local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
       backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.cellHeight))
       backSprie:ignoreAnchorPointForPosition(false);
       backSprie:setAnchorPoint(ccp(0,0));
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
       cell:addChild(backSprie,1)

       
      local mIcon=nil
       if self.functionTb[idx+1].icon=="mainBtnCheckpoint_Down.png" then
         mIcon=CCSprite:createWithSpriteFrameName("Icon_BG.png")
         mIcon:setAnchorPoint(ccp(0,0.5))
         mIcon:setScale(100/78)
         mIcon:setPosition(ccp(10,backSprie:getContentSize().height/2))
         backSprie:addChild(mIcon,1)

         local mIcon2=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
         mIcon2:setScale(78/100)
         --mIcon:setAnchorPoint(ccp(0,0.5))
         mIcon2:setPosition(ccp(mIcon:getContentSize().width/2,mIcon:getContentSize().height/2))
         mIcon:addChild(mIcon2,2)
       else
         mIcon=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
         mIcon:setAnchorPoint(ccp(0,0.5))
         mIcon:setPosition(ccp(10,backSprie:getContentSize().height/2))
         backSprie:addChild(mIcon,2)
       end

       local fontSize = 28
       local fontWidth = 250
       if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
          fontSize = 25
          fontWidth = 280
       end
       local qualityLb=GetTTFLabelWrap(getlocal(self.functionTb[idx+1].nameKey),fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
       qualityLb:setAnchorPoint(ccp(0,1))
       qualityLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width*mIcon:getScale()+15,backSprie:getContentSize().height-30))
       backSprie:addChild(qualityLb)
       qualityLb:setColor(G_ColorGreen2)
       
       local descLb=GetTTFLabelWrap(getlocal(self.functionTb[idx+1].descKey),22,CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
       descLb:setAnchorPoint(ccp(0,1))
       descLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width*mIcon:getScale()+15,backSprie:getContentSize().height-70))
       backSprie:addChild(descLb)
       



       local function onSelectAll()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                self.functionTb[idx+1].callBack()
            end
       end
       local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectAll,nil,getlocal("allianceWar_enter"),25)
       selectAllItem:setAnchorPoint(ccp(1,0.5))
       local selectAllBtn=CCMenu:createWithItem(selectAllItem);
       selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2);
       selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2))
       backSprie:addChild(selectAllBtn)
       
       
       return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--点击tab页签 idx:索引
function allianceFunctionDialog:tabClick(idx)
        PlayEffect(audioCfg.mouseClick)
        
        for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
            self:getDataByType(idx)
            
         else
            v:setEnabled(true)
         end
    end

    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function allianceFunctionDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function allianceFunctionDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,120)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,800)
        end
    end
end

function allianceFunctionDialog:tick()

end

function allianceFunctionDialog:dispose()
    self.expandIdx=nil

    self=nil

end




