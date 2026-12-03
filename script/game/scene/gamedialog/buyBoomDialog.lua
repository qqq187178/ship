buyBoomDialog=commonDialog:new()

function buyBoomDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.itemsTable={}
    
    self.layerNum=layerNum

    self.buyItemTab = {} -- 购买按钮item的Tab
    self.buyLabelTab = {} -- 购买所需钻石数的label
   
    return nc
end

--设置或修改每个Tab页签
function buyBoomDialog:resetTab()

end

-- 实时刷新购买按钮状态
function buyBoomDialog:judgeIsMaxBoom()

    -- 最大繁荣度与当前值的差值
    local diffBoom = boomVoApi:getMaxBoom()-boomVoApi:getCurBoom()
    if self.buyItemTab then
        local count = SizeOfTable(self.buyItemTab)
        for k,v in pairs(self.buyItemTab) do
            local enable = true
            if k==count then
                if boomVoApi:getCurBoom()>=boomVoApi:getMaxBoom() then
                    enable = false
                end
            else
                if diffBoom<(boomVoApi:getMaxBoom()*boomCfg.gemsGetBoom[k]) then
                    enable = false
                end
            end
            if v:isEnabled()~=enable then
                v:setEnabled(enable)
            end
        end
    end
end

--设置对话框里的tableView
function buyBoomDialog:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-180),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    
    self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-240))
    
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-100))
    
    local nameLb = GetTTFLabelWrap(getlocal("boom_buy_dialog_prompt"),24,CCSizeMake(32*15,0),kCCTextAlignmentLeft,kCCTextAlignmentCenter)
    nameLb:setAnchorPoint(ccp(0.5,0.5));
    nameLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-140));
    self.bgLayer:addChild(nameLb,2);
    
    -- if self.isPrestige==true then
    --     local acceptLb = GetTTFLabel(getlocal("reputation_scene_have_accept"),32);
    --     acceptLb:setAnchorPoint(ccp(0.5,0.5));
    --     acceptLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-160));
    --     self.bgLayer:addChild(acceptLb,2);
    --     acceptLb:setColor(G_ColorRed)
    -- end
    self:judgeIsMaxBoom()

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function buyBoomDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
   
        return 3

   elseif fn=="tableCellSizeForIndex" then
    
       local tmpSize=CCSizeMake(400,150)
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
       local rect = CCRect(0, 0, 50, 50);
       local capInSet = CCRect(20, 20, 10, 10);
       local function cellClick(hd,fn,idx)
           --return self:cellClick(idx)
       end
       
       local hei=150-4

       local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
       backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, hei))
       backSprie:ignoreAnchorPointForPosition(false);
       backSprie:setAnchorPoint(ccp(0,0));
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
       cell:addChild(backSprie,1)
       if idx==0 then
       
          local photoSp = CCSprite:createWithSpriteFrameName("Icon_boom_buy_1.png");
          photoSp:setAnchorPoint(ccp(0,0.5));
          photoSp:setPosition(ccp(10,backSprie:getContentSize().height/2));
          cell:addChild(photoSp,2);

          local buyPercent = "10%%"
          local gemsCost = nil
          if boomCfg.gemsGetBoom then
              buyPercent = (boomCfg.gemsGetBoom[1]*100).."%%"
              local buyBoom = math.floor(boomVoApi:getMaxBoom()*boomCfg.gemsGetBoom[1])
              gemsCost = boomVoApi:getGemsCost(buyBoom)
          end

          local desLb1 = GetTTFLabelWrap(getlocal("boom_buy_about_percent",{buyPercent}),24,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCTextAlignmentCenter);
          desLb1:setAnchorPoint(ccp(0,1));
          desLb1:setPosition(ccp(110,135));
          cell:addChild(desLb1,2)
          
          if gemsCost then
              local desLb2 = GetTTFLabel(getlocal("boom_buy_need_gold",{gemsCost}),24);
              desLb2:setAnchorPoint(ccp(0,0.5));
              desLb2:setPosition(ccp(110,40));
              cell:addChild(desLb2,2);
              self.buyLabelTab[1] = desLb2
          end
          
          local function touch1()
              if self.tv:getIsScrolled()==true then
                  return
              end
              PlayEffect(audioCfg.mouseClick)
              local function buyGems()
                  if G_checkClickEnable()==false then
                      do
                          return
                      end
                  end
                  vipVoApi:showRechargeDialog(self.layerNum+1)
              end
              -- 购买10%繁荣度
              local buyBoom = math.floor(boomVoApi:getMaxBoom()*boomCfg.gemsGetBoom[1])
              local gemsCost = boomVoApi:getGemsCost(buyBoom)
              if playerVo.gems<gemsCost then
                  local num=gemsCost-playerVo.gems
                  local smallD=smallDialog:new()
                  smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{10,playerVo.gems,num}),nil,self.layerNum+1)
              else
                  local function touchBuyBoom()
                      local function serverBuyBoom(fn,data)
                          local ret,sData=base:checkServerData(data)
                          if ret==true then
                              self:judgeIsMaxBoom()
                              if sData.data and sData.data.boom_add then
                                  local buyBoom = sData.data.boom_add
                                  smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boom_buy_success",{buyBoom}),28)
                              end
                          end
                      end
                      socketHelper:getOrBuyBoom(2,1,serverBuyBoom)
                  end
                  local smallD=smallDialog:new()
                  smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuyBoom,getlocal("dialog_title_prompt"),getlocal("boom_buy_prompt",{gemsCost,buyBoom}),nil,self.layerNum+1)
              end
          end
          local menuItem1 = GetButtonItem("player_btn.png","player_btn_down.png","player_btn_down.png",touch1,10,nil,nil)
          local menu1 = CCMenu:createWithItem(menuItem1);
          menu1:setPosition(ccp(520,70));
          menu1:setTouchPriority(-(self.layerNum-1)*20-2);
          cell:addChild(menu1,3);
          self.buyItemTab[idx+1] = menuItem1

       elseif idx==1 then
          local photoSp = CCSprite:createWithSpriteFrameName("Icon_boom_buy_2.png");
          photoSp:setAnchorPoint(ccp(0,0.5));
          photoSp:setPosition(ccp(10,backSprie:getContentSize().height/2));
          cell:addChild(photoSp,2);

          local buyPercent = "50%%"
          local gemsCost = nil
          if boomCfg.gemsGetBoom then
              buyPercent = (boomCfg.gemsGetBoom[2]*100).."%%"
              local buyBoom = math.floor(boomVoApi:getMaxBoom()*boomCfg.gemsGetBoom[2])
              gemsCost = boomVoApi:getGemsCost(buyBoom)
          end

          local desLb1 = GetTTFLabelWrap(getlocal("boom_buy_about_percent",{buyPercent}),24,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCTextAlignmentCenter);
          desLb1:setAnchorPoint(ccp(0,1));
          desLb1:setPosition(ccp(110,135));
          cell:addChild(desLb1,2);
          
          if gemsCost then
              local desLb2 = GetTTFLabel(getlocal("boom_buy_need_gold",{gemsCost}),24);
              desLb2:setAnchorPoint(ccp(0,0.5));
              desLb2:setPosition(ccp(110,40));
              cell:addChild(desLb2,2);
              self.buyLabelTab[2] = desLb2
          end
          
          local function touch1()
              PlayEffect(audioCfg.mouseClick)
              if self.tv:getIsScrolled()==true then
                  return
              end
              local function buyGems()
                  if G_checkClickEnable()==false then
                      do
                          return
                      end
                  end
                  vipVoApi:showRechargeDialog(self.layerNum+1)
              end
              local buyBoom = math.floor(boomVoApi:getMaxBoom()*boomCfg.gemsGetBoom[2])
              local gemsCost = boomVoApi:getGemsCost(buyBoom)
              if playerVo.gems<gemsCost then
                  local num=gemsCost-playerVo.gems
                  local smallD=smallDialog:new()
                  smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{10,playerVo.gems,num}),nil,self.layerNum+1)
              else
                  local function touchBuyBoom()
                      local function serverBuyBoom(fn,data)
                          local ret,sData=base:checkServerData(data)
                          if ret==true then
                              self:judgeIsMaxBoom()
                              if sData.data and sData.data.boom_add then
                                  local buyBoom = sData.data.boom_add
                                  smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boom_buy_success",{buyBoom}),28)
                              end
                          end
                      end
                      socketHelper:getOrBuyBoom(2,2,serverBuyBoom)
                  end
                  local smallD=smallDialog:new()
                  smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuyBoom,getlocal("dialog_title_prompt"),getlocal("boom_buy_prompt",{gemsCost,buyBoom}),nil,self.layerNum+1)
              end
          end
          local menuItem1 = GetButtonItem("player_btn.png","player_btn_down.png","player_btn_down.png",touch1,10,nil,nil)
          local menu1 = CCMenu:createWithItem(menuItem1);
          menu1:setPosition(ccp(520,70));
          menu1:setTouchPriority(-(self.layerNum-1)*20-2);
          cell:addChild(menu1,3);
          self.buyItemTab[idx+1] = menuItem1
          
       elseif idx==2 then
          local photoSp = CCSprite:createWithSpriteFrameName("Icon_boom_buy_3.png");
          photoSp:setAnchorPoint(ccp(0,0.5));
          photoSp:setPosition(ccp(10,backSprie:getContentSize().height/2));
          cell:addChild(photoSp,2);

          local gemsCost = nil
          if boomCfg.gemsGetBoom then
              local buyBoom = boomVoApi:getMaxBoom()-boomVoApi:getCurBoom()
              if buyBoom<=0 then
                  buyBoom = 0
              end
              gemsCost = boomVoApi:getGemsCost(buyBoom)
          end

          local desLb1 = GetTTFLabelWrap(getlocal("boom_buy_all"),24,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCTextAlignmentCenter);
          desLb1:setAnchorPoint(ccp(0,1));
          desLb1:setPosition(ccp(110,135));
          cell:addChild(desLb1,2);
          
          if gemsCost then
              local desLb2 = GetTTFLabel(getlocal("boom_buy_need_gold",{gemsCost}),24);
              desLb2:setAnchorPoint(ccp(0,0.5));
              desLb2:setPosition(ccp(110,40));
              cell:addChild(desLb2,2);
              self.buyLabelTab[3] = desLb2
          end
          
          local function touch1()
              if self.tv:getIsScrolled()==true then
                  return
              end
              PlayEffect(audioCfg.mouseClick)
              local function buyGems()
                  if G_checkClickEnable()==false then
                      do
                          return
                      end
                  end
                  vipVoApi:showRechargeDialog(self.layerNum+1)
              end
              local buyBoom = boomVoApi:getMaxBoom()-boomVoApi:getCurBoom()
              local gemsCost = boomVoApi:getGemsCost(buyBoom)
              if playerVo.gems<gemsCost then
                  local num=gemsCost-playerVo.gems
                  local smallD=smallDialog:new()
                  smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{40,playerVo.gems,num}),nil,self.layerNum+1)
              else
                  local function touchBuyBoom()
                      local function serverBuyBoom(fn,data)
                          local ret,sData=base:checkServerData(data)
                          if ret==true then
                              self:judgeIsMaxBoom()
                              if sData.data and sData.data.boom_add then
                                  local buyBoom = sData.data.boom_add
                                  smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boom_buy_success",{buyBoom}),28)
                              end
                          end
                      end
                      socketHelper:getOrBuyBoom(2,3,serverBuyBoom)
                  end
                  local smallD=smallDialog:new()
                  smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuyBoom,getlocal("dialog_title_prompt"),getlocal("boom_buy_prompt",{gemsCost,buyBoom}),nil,self.layerNum+1)
              end
          end
          local menuItem1 = GetButtonItem("player_btn.png","player_btn_down.png","player_btn_down.png",touch1,10,nil,nil)
          local menu1 = CCMenu:createWithItem(menuItem1);
          menu1:setPosition(ccp(520,70));
          menu1:setTouchPriority(-(self.layerNum-1)*20-2);
          cell:addChild(menu1,3);
          self.buyItemTab[idx+1] = menuItem1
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

--点击tab页签 idx:索引
function buyBoomDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)    
    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function buyBoomDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function buyBoomDialog:cellClick(idx)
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

function buyBoomDialog:tick()
    -- 刷新花费钻石的数量
    if self.buyLabelTab then
        local count = SizeOfTable(self.buyLabelTab)
        for k,v in pairs(self.buyLabelTab) do 
            local buyBoom = 0
            local gemsCost = 0
            if k==count then
                buyBoom = boomVoApi:getMaxBoom() - boomVoApi:getCurBoom()
            else
                buyBoom = math.floor(boomVoApi:getMaxBoom()*boomCfg.gemsGetBoom[k])
            end
            gemsCost = boomVoApi:getGemsCost(buyBoom)
            v:setString(getlocal("boom_buy_need_gold",{gemsCost}))
        end
    end

    self:judgeIsMaxBoom()
end

function buyBoomDialog:dispose()

    self.leftBtn = nil
    self.expandIdx = nil
    self.itemsTable = nil
    self.layerNum = nil
    self.buyItemTab = nil -- 购买按钮item的Tab
    self.buyLabelTab = nil -- 购买所需钻石数的label

    self = nil
end




