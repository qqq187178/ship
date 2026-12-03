isLandStateDialog=commonDialog:new()

function isLandStateDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.islandStateTab={}
    self.expandHeight=G_VisibleSize.height-140
    self.normalHeight=130
    self.extendSpTag=113
    self.headTab={}
    self.protectLabel=nil
    self.itemSoltTab={}
    self.timeLbTab={}
    self.timeLbTab2={}
    self.callbackNum=0

    self.openDoorTime=-1 --开门动画等待时间

    self.canUpdateTech=false -- 是否可以拉关卡buff数据
    
    G_ap("boatImage/newUI2/newUI_store")
    return nc
end

--设置或修改每个Tab页签
function isLandStateDialog:resetTab()

    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
             tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
             --self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-66+5))
             --self.panelLineBg:setContentSize(CCSizeMake(600,770))
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
    v:setVisible(false)
    v:setEnabled(false)
         index=index+1
    end
end

--设置对话框里的tableView
function isLandStateDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

   local bkgSp = CCSprite:createWithSpriteFrameName("newStore_bkg.jpg")
    bkgSp:setPosition(G_SW*0.5, G_SH-80)
    bkgSp:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(bkgSp)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH-290),nil)
    self.bgLayer:setTouchPriority(-41)
    self.tv:setTableViewTouchPriority(-43)
    self.tv:setPosition(ccp(0,5))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    self.islandStateTab=shopVoApi:getIslandState()
    

    local isMultiples=false
    local numStr=""
    -- 仓库保护资源量*2
    local vipPrivilegeSwitch=base.vipPrivilegeSwitch
    if vipPrivilegeSwitch and vipPrivilegeSwitch.vps==1 then
        local vipRelatedCfg=playerCfg.vipRelatedCfg or {}
        local protectResources=vipRelatedCfg.protectResources or {}
        if protectResources and protectResources[1] and protectResources[2] then
            local needVipLevel=protectResources[1]
            local num=protectResources[2]
            local vipLevel=playerVoApi:getVipLevel()
            if vipLevel>=needVipLevel then
                isMultiples=true
                numStr="(*"..num..")"
            end
        end
    end
    local protectResource =FormatNumber(buildingVoApi:getProtectResource())
    if isMultiples==true then
        self.protectLabel = GetTTFLabelWrap(getlocal("resource_protected_tip",{protectResource..numStr}),G_getLS(22,18),CCSizeMake(G_SW-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop);
    else
        self.protectLabel = GetTTFLabelWrap(getlocal("resource_protected_tip",{protectResource}),G_getLS(22,18),CCSizeMake(G_SW-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop);
    end
    self.protectLabel:setAnchorPoint(ccp(0,0));
    self.protectLabel:setPosition(ccp(20,G_VisibleSize.height-250));
    self.bgLayer:addChild(self.protectLabel,1);
    
    self.itemSoltTab=useItemSlotVoApi:getAllSlots();

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function isLandStateDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       if self.selectedTabIndex==0 then
           return 6
       elseif self.selectedTabIndex==1 then
            return 4
       end

   elseif fn=="tableCellSizeForIndex" then
       local tmpSize
       if self.selectedTabIndex==1 then
           tmpSize=CCSizeMake(400,200)
           
       else
           if self.expandIdx["k"..idx]~=nil then
              tmpSize=CCSizeMake(600,self.expandHeight)
           else
              tmpSize=CCSizeMake(600,self.normalHeight)
           end
           
       end

       return  tmpSize
   elseif fn=="tableCellAtIndex" then
       
       if self.selectedTabIndex==0 then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            self:loadCCTableViewCell(cell,idx)
            return cell
       
       elseif self.selectedTabIndex==1 then
           local cell=CCTableViewCell:new()
           cell:autorelease()
           local rect = CCRect(0, 0, 50, 50);
           local capInSet = CCRect(20, 20, 10, 10);
           local function cellClick(hd,fn,idx)
               return self:cellClick(idx)
           end
           local tmpSize
           if self.selectedTabIndex==1 then
               tmpSize=CCSizeMake(G_SW-10,200-5)
               
           else
               tmpSize=CCSizeMake(G_SW-10,120-5)

           end
           local backSprie=G_addScale9Sp(cell, ccp(5,5), "newUI_bkg.png", CCRect(25,25,1,1), tmpSize, {anchorCcp=ccp(0,0), layerNum=-42, callFun=cellClick, touchNum=5, tag=1000+idx} )
           
           local m_index = self.islandStateTab[idx+1].sid
           local lbName=GetTTFLabel(getlocal(self.islandStateTab[idx+1].name),26)
           lbName:setPosition(150,150)
           lbName:setAnchorPoint(ccp(0,0.5));
           cell:addChild(lbName,2)
           
           
           
           local sprite = CCSprite:createWithSpriteFrameName(self.islandStateTab[idx+1].icon);
           sprite:setAnchorPoint(ccp(0,0.5));
           sprite:setPosition(20,120)
           cell:addChild(sprite,2)
           
           local labelSize = CCSize(300, 100);
           local lbDescription=GetTTFLabelWrap(getlocal(self.islandStateTab[idx+1].description),22,labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
           lbDescription:setPosition(130,80)
           lbDescription:setAnchorPoint(ccp(0,0.5));
           cell:addChild(lbDescription,2)
           
        local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
        gemIcon:setPosition(ccp(40,50));
        cell:addChild(gemIcon,2)

           local lbPrice=GetTTFLabel(self.islandStateTab[idx+1].gemCost,24)
           lbPrice:setPosition(60,50)
           lbPrice:setAnchorPoint(ccp(0,0.5));
           cell:addChild(lbPrice,2)
           
           local propId=0
           if idx==0 then
              propId=11
           elseif idx==1 then
              propId=12
           elseif idx==2 then
              propId=13
           elseif idx==3 then
              propId=14
           end
           
           local lbNum=GetTTFLabel(getlocal("propHave")..bagVoApi:getItemNumId(propId),22)
           lbNum:setPosition(20,23)
           lbNum:setAnchorPoint(ccp(0,0.5));
           cell:addChild(lbNum,2)

           local timeStr=useItemSlotVoApi:getLeftTimeById(propId)
           if timeStr~=nil then
               local timeLb=GetTTFLabel(GetTimeForItemStr(timeStr),24)
               timeLb:setPosition(backSprie:getContentSize().width-30,backSprie:getContentSize().height-30)
               timeLb:setAnchorPoint(ccp(1,0.5));
               timeLb:setColor(G_ColorYellow)
               backSprie:addChild(timeLb,2)
               self.timeLbTab2[propId]=timeLb
           end

          
           
            if bagVoApi:getItemNumId(propId)>0 then
                function touch1()
                    -- 0604添加tv拖动判断
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        local function callbackUseProc(fn,data)
                            --local retTb=OBJDEF:decode(data)
                            if base:checkServerData(data)==true then
                                local pid="p"..propId
                                --统计使用物品
                                statisticsHelper:useItem(pid,1)
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[pid].name)}),28)
                                self:reloadAndRemenber()
                            end
                        end           
                        socketHelper:useProc(propId,nil,callbackUseProc)
                    end
                end
                
                local menuItem1 = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",touch1,11,getlocal("use"),22)
                local menu1 = CCMenu:createWithItem(menuItem1);
                menu1:setPosition(ccp(490,50));
                menu1:setTouchPriority(-42);
                cell:addChild(menu1,3);

            else
                local function touch1()
                    -- 0604添加tv拖动判断
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        local function touchBuy()
                            -- 0604添加tv拖动判断
                            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                                if G_checkClickEnable()==false then
                                    do
                                        return
                                    end
                                else
                                    base.setWaitTime=G_getCurDeviceMillTime()
                                end
                                local function callbackUseProc(fn,data)
                                    --local retTb=OBJDEF:decode(data)
                                    if base:checkServerData(data)==true then
                                        local pid="p"..propId
                                        --统计购买物品
                                        statisticsHelper:buyItem(pid,propCfg[pid].gemCost,1,propCfg[pid].gemCost)
                                        --统计使用物品
                                        statisticsHelper:useItem(pid,1)
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[pid].name)}),28)
                                        self:reloadAndRemenber()
                                    end
                                end
                                socketHelper:useProc(propId,1,callbackUseProc)
                            end
                        end
                        local function buyGems()
                            -- 0604添加tv拖动判断
                            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                                if G_checkClickEnable()==false then
                                    do
                                        return
                                    end
                                else
                                    base.setWaitTime=G_getCurDeviceMillTime()
                                end
                                vipVoApi:showRechargeDialog(self.layerNum+1)
                            end
                        end
                        local pid="p"..propId
                        if playerVo.gems<tonumber(propCfg[pid].gemCost) then
                            local num=tonumber(propCfg[pid].gemCost)-playerVo.gems
                            local smallD=smallDialog:new()
                                 smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(propCfg[pid].gemCost),playerVo.gems,num}),nil,self.layerNum+1)
                        else
                            local smallD=smallDialog:new()
                                 smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("prop_buy_tip",{propCfg[pid].gemCost,getlocal(propCfg[pid].name)}),nil,self.layerNum+1)
                        end
                    end
                end
                
                local menuItem1 = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",touch1,11,getlocal("buyAndUse"),G_getLS(20,16))
                local menu1 = CCMenu:createWithItem(menuItem1);
                menu1:setPosition(ccp(490,50));
                menu1:setTouchPriority(-42);
                cell:addChild(menu1,3);
            end
            return cell
       end
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
      
   elseif fn=="ccScrollEnable" then
      if newGuidMgr:isNewGuiding()==true then
           return 0
      else
           return 1
      end    
   end
end

--点击tab页签 idx:索引
function isLandStateDialog:tabClick(idx)
        PlayEffect(audioCfg.mouseClick)    
        for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            
            
            
            self:doUserHandler()
            
            
         else
            v:setEnabled(true)
         end
    end
    if self.selectedTabIndex==0 then
        self.tv:setPosition(ccp(30,40))
        self.protectLabel:setVisible(true)
    self.tv:setViewSize(CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-130))

         -- self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-66+5))
         -- self.panelLineBg:setContentSize(CCSizeMake(600,770))
    else
        self.protectLabel:setVisible(false)
        self.islandStateTab=shopVoApi:getIslandState()
        self.tv:setPosition(ccp(30,30))
        
        -- self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-66))
        --  self.panelLineBg:setContentSize(CCSizeMake(600,780))
    self.tv:setViewSize(CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120))
    end

    self.tv:reloadData()
    
    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function isLandStateDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function isLandStateDialog:cellClick(idx)
    if self.selectedTabIndex==1 then
        return
    end
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            --self.requires[idx-1000+1]:dispose()
            --self.requires[idx-1000+1]=nil
            --self.allCellsBtn[idx-1000+1]=nil
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
        end
    end
end

--创建或刷新CCTableViewCell
function isLandStateDialog:loadCCTableViewCell(cell,idx,refresh)
    local expanded=false
       if self.expandIdx["k"..idx]==nil then
             expanded=false
       else
             expanded=true
       end
       if expanded then
            cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.expandHeight))
       else
            cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.normalHeight))
       end
       local rect = CCRect(0, 0, 50, 50);
       local function cellClick(hd,fn,idx)
               if idx~=1000 then
                    return self:cellClick(idx)
               end
       end
       
       local headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg.png",CCRect(25,25,1,1),cellClick)
       headerSprie:setContentSize(CCSizeMake(G_SW-10, self.normalHeight-5))
       headerSprie:ignoreAnchorPointForPosition(false);
       headerSprie:setAnchorPoint(ccp(0,0));
       headerSprie:setTag(1000+idx)
       headerSprie:setIsSallow(false)
       headerSprie:setTouchPriority(-42)
       headerSprie:setPosition(ccp(0,cell:getContentSize().height-headerSprie:getContentSize().height));
       cell:addChild(headerSprie)
       
       local propId=0
       local propIdType = 0
       if idx==1 then
          propIdType=5
       elseif idx==2 then
          propIdType=1
       elseif idx==3 then
          propIdType=2
       elseif idx==4 then
          propIdType=3
       elseif idx==5 then
          propIdType=4
       end
       for k,v in pairs(useItemSlotVoApi:getAllSlots()) do
           if propCfg["p"..k].buffType==propIdType then
              propId=k
              break
           end
        end 
       local timeStr=useItemSlotVoApi:getLeftTimeById(propId)
       if timeStr~=nil then
           local timeLb=GetTTFLabel(GetTimeForItemStr(timeStr),24)
           timeLb:setPosition(headerSprie:getContentSize().width-30,headerSprie:getContentSize().height-30)
           timeLb:setAnchorPoint(ccp(1,0.5));
           timeLb:setColor(G_ColorYellow)
           headerSprie:addChild(timeLb,2)
           self.timeLbTab[propId]=timeLb
       end

       local sprite;
       local lbName=GetTTFLabel(" ",26)
       local xPos = 150
        local lbtextSize=23
       if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="de" then
          xPos = 130
       elseif G_getCurChoseLanguage()=="in" or G_getCurChoseLanguage()=="es" then
        lbtextSize=20
        xPos = 130
       end

       lbName:setPosition(xPos,headerSprie:getContentSize().height-35)
       lbName:setAnchorPoint(ccp(0,0.5));
       headerSprie:addChild(lbName,2)
       local lbSize
       if idx == 0 then
            lbSize = CCSizeMake(23*10,0)
        else
            lbSize = CCSizeMake(23*15,0)
        end
       local lbPrNum=GetTTFLabel(getlocal("capacity"),lbtextSize)
       --local lbPrNum=GetTTFLabelWrap(" ",23,lbSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
       lbPrNum:setPosition(xPos,headerSprie:getContentSize().height-70)
       lbPrNum:setAnchorPoint(ccp(0,0.5));
       lbPrNum:setTag(30)
       headerSprie:addChild(lbPrNum,2)
       
       
       self.headTab[idx]=headerSprie
       
       local timerSpriteLv;
       if idx~=0 then

           local lbNum=GetTTFLabel(getlocal("capacity"),lbtextSize)
           lbNum:setPosition(xPos,headerSprie:getContentSize().height-100)
           lbNum:setAnchorPoint(ccp(0,0.5));
           headerSprie:addChild(lbNum,2)

           AddProgramTimer(headerSprie,ccp(xPos+135+lbNum:getContentSize().width,headerSprie:getContentSize().height-100),21,22," ","newUI_proBkg2.png","newUI_pro2.png",23)
           timerSpriteLv = headerSprie:getChildByTag(21);
           timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")

       end
       local r1P,r2P,r3P,r4P,rGP = buildingVoApi:getResourcePercent();
              
       if idx==0 then
           sprite = CCSprite:createWithSpriteFrameName("resourse_icon_gem.png");
           lbName:setString(getlocal("gem"));
           lbPrNum:setString(getlocal("ownedGem",{playerVoApi:getGems()}));
           
            local function touch()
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
                    vipVoApi:showRechargeDialog(4)
                end
            end

            local menuItem1 = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",touch,11,getlocal("moreMoney"),22)
            local menu1 = CCMenu:createWithItem(menuItem1);
            menu1:setPosition(ccp(520,50));
            menu1:setTouchPriority(-42);
            headerSprie:addChild(menu1,3);

           
       elseif idx==1 then
            sprite = CCSprite:createWithSpriteFrameName("resourse_normal_gold.png");
            lbName:setString(getlocal("money"));
            
            local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(5)
            lbPrNum:setString(getlocal("produceSpeed",{bspeed}));
            
            local pre = playerVoApi:getGold()/bcapacity*100
            timerSpriteLv:setPercentage(rGP)
            local proLb = timerSpriteLv:getChildByTag(22);
            local tempStr = FormatNumber(playerVoApi:getGold()).."/"..FormatNumber(bcapacity)

            proLb=tolua.cast(proLb,"CCLabelTTF")
            proLb:setString(tempStr)
            
            if  acCrystalYieldVoApi~=nil  and acCrystalYieldVoApi:getAcVo()~=nil and base.serverTime > acCrystalYieldVoApi:getAcVo().st and base.serverTime<acCrystalYieldVoApi:getAcVo().et then
                local strAc=getlocal("crystalYieldEffect")
                local acLb=GetTTFLabel(strAc,23)
                acLb:setColor(G_ColorYellowPro)
                acLb:setAnchorPoint(ccp(0,0.5));
                acLb:setPosition(ccp(lbPrNum:getPositionX()+lbPrNum:getContentSize().width+20,lbPrNum:getPositionY()))
                headerSprie:addChild(acLb,2)
                lbPrNum:setString(getlocal("produceSpeed",{bspeed}));

            end

       elseif idx==2 then
            sprite = CCSprite:createWithSpriteFrameName("resourse_normal_metal.png");
            lbName:setString(getlocal("metal"));
            local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(1)
            lbPrNum:setString(getlocal("produceSpeed",{bspeed}));
            
            local pre = playerVoApi:getR1()/bcapacity*100
            timerSpriteLv:setPercentage(r1P)
            local proLb = timerSpriteLv:getChildByTag(22);
            local tempStr = FormatNumber(playerVoApi:getR1()).."/"..FormatNumber(tonumber(bcapacity))
             proLb=tolua.cast(proLb,"CCLabelTTF")
            proLb:setString(tempStr)
            
       elseif idx==3 then
            sprite = CCSprite:createWithSpriteFrameName("resourse_normal_oil.png");
            lbName:setString(getlocal("oil"));
            local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(2)
            lbPrNum:setString(getlocal("produceSpeed",{bspeed}));
            
            local pre = playerVoApi:getR2()/bcapacity*100
            timerSpriteLv:setPercentage(r2P)
            local proLb = timerSpriteLv:getChildByTag(22);
            local tempStr = FormatNumber(playerVoApi:getR2()).."/"..FormatNumber(bcapacity)
             proLb=tolua.cast(proLb,"CCLabelTTF")
            proLb:setString(tempStr)
            
            
       elseif idx==4 then
            sprite = CCSprite:createWithSpriteFrameName("resourse_normal_silicon.png");
            lbName:setString(getlocal("silicon"));
            local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(3)
            lbPrNum:setString(getlocal("produceSpeed",{bspeed}));
            
            local pre = playerVoApi:getR3()/bcapacity*100
            timerSpriteLv:setPercentage(r3P)
            local proLb = timerSpriteLv:getChildByTag(22);
            local tempStr = FormatNumber(playerVoApi:getR3()).."/"..FormatNumber(bcapacity)
             proLb=tolua.cast(proLb,"CCLabelTTF")
            proLb:setString(tempStr)

       elseif idx==5 then
            sprite = CCSprite:createWithSpriteFrameName("resourse_normal_uranium.png");
            lbName:setString(getlocal("uranium"));
            local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(4)
            lbPrNum:setString(getlocal("produceSpeed",{bspeed}));
            
            local pre = playerVoApi:getR4()/bcapacity*100
            timerSpriteLv:setPercentage(r4P)
            local proLb = timerSpriteLv:getChildByTag(22);
            local tempStr = FormatNumber(playerVoApi:getR4()).."/"..FormatNumber(bcapacity)
             proLb=tolua.cast(proLb,"CCLabelTTF")
            proLb:setString(tempStr)
       end
       sprite:setAnchorPoint(ccp(0,0.5));
       sprite:setScale(0.8)
       sprite:setPosition(20,headerSprie:getContentSize().height/2)
       headerSprie:addChild(sprite,2)
        
       --显示加减号
       if idx~=0 then
           local btn
           local btnY=20
           local offX=0
           if G_getCurChoseLanguage()=="ru" then
                offX=13
           end
           if expanded==false then
               btn=CCSprite:createWithSpriteFrameName("newUI_plus1.png")
           else
               btn=CCSprite:createWithSpriteFrameName("newUI_min1.png")
           end
           btn:setAnchorPoint(ccp(0,0))
           btn:setPosition(ccp(headerSprie:getContentSize().width-btn:getContentSize().width-15+offX,btnY))
           headerSprie:addChild(btn)
           btn:setTag(self.extendSpTag)
       end
       
       
       if expanded==true then --显示展开信息
       
          local function touchHander()
          
          end
          local rect = CCRect(0, 0, 50, 50);
            local capInSet = CCRect(25, 25, 1, 1);
            local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemInforBg.png",capInSet,touchHander)
            exBg:setAnchorPoint(ccp(0,0))
            exBg:setContentSize(CCSize(G_SW-10,self.expandHeight-self.normalHeight))
            exBg:setPosition(ccp(0,0))
            exBg:setTag(2)
            cell:addChild(exBg)
        if idx==1 then
           self:exbgCellForId(10,exBg,G_VisibleSize.height-480)
           self:exbgCellForId(25,exBg,G_VisibleSize.height-480-200)
           self:exbgCellForId(30,exBg,G_VisibleSize.height-480-400)
        
        elseif idx==2 then
           self:exbgCellForId(6,exBg,G_VisibleSize.height-480)
           self:exbgCellForId(21,exBg,G_VisibleSize.height-480-200)
           self:exbgCellForId(26,exBg,G_VisibleSize.height-480-400)
        elseif idx==3 then
           self:exbgCellForId(7,exBg,G_VisibleSize.height-480)
           self:exbgCellForId(22,exBg,G_VisibleSize.height-480-200)
           self:exbgCellForId(27,exBg,G_VisibleSize.height-480-400)
        elseif idx==4 then
           self:exbgCellForId(8,exBg,G_VisibleSize.height-480)
           self:exbgCellForId(23,exBg,G_VisibleSize.height-480-200)
           self:exbgCellForId(28,exBg,G_VisibleSize.height-480-400)
        elseif idx==5 then
           self:exbgCellForId(9,exBg,G_VisibleSize.height-480)
           self:exbgCellForId(24,exBg,G_VisibleSize.height-480-200)
           self:exbgCellForId(29,exBg,G_VisibleSize.height-480-400)
        end
            
            
       
       end

end

function isLandStateDialog:exbgCellForId(id,parent,m_height)

       local pid="p"..id;
           local lbName=GetTTFLabelWrap(getlocal(propCfg[pid].name),26,CCSizeMake(26*12,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
           lbName:setPosition(130,150+m_height)
           lbName:setAnchorPoint(ccp(0,0.5));
           parent:addChild(lbName,2)
           
           local lbNum=GetTTFLabel(getlocal("propHave")..bagVoApi:getItemNumId(id),22)
           lbNum:setPosition(520,23+m_height+10)
           lbNum:setAnchorPoint(ccp(0.5,0.5));
           parent:addChild(lbNum,2)

            local iconX = 70
           
           -- 资源图标
           local sprite = CCSprite:createWithSpriteFrameName(propCfg[pid].icon);
           sprite:setAnchorPoint(ccp(0.5,0.5));
           sprite:setPosition(iconX, 120+m_height)
           parent:addChild(sprite,2)

            if propCfg[pid] and propCfg[pid].useGetResource and propCfg[pid].iconbg and propCfg[pid].picNums then
                -- 资源图标背景
                local iconbg = G_addSp(parent, ccp(iconX,120+m_height), propCfg[pid].iconbg, {childNum=1, anchorCcp=ccp(0.5, 0.5)})

                -- 资源数量
                if sprite then
                    local numLb = G_addLb(sprite, ccp(G_getW(sprite)/2, G_getH(sprite) - 19), FormatNumber(propCfg[pid].picNums), 20, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=ccc3(210, 183, 141)})
                end
            end
           
           local labelSize = CCSize(270, 100);
           local lbDescription=GetTTFLabelWrap(getlocal(propCfg[pid].description),22,labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
           lbDescription:setPosition(130,75+m_height)
           lbDescription:setAnchorPoint(ccp(0,0.5));
           parent:addChild(lbDescription,2)
           
            local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
            gemIcon:setPosition(ccp(520,50+m_height+110));
            parent:addChild(gemIcon,2)

           local lbPrice=GetTTFLabel(propCfg[pid].gemCost,24)
           lbPrice:setPosition(gemIcon:getPositionX()+30,gemIcon:getPositionY())
           lbPrice:setAnchorPoint(ccp(0,0.5));
           parent:addChild(lbPrice,2)
           
           local lineSprite = CCSprite:createWithSpriteFrameName("newUI_line.png");
           lineSprite:setAnchorPoint(ccp(0,0.5));
           lineSprite:setPosition(20,m_height)
           parent:addChild(lineSprite,2)
           
           if bagVoApi:getItemNumId(id)>0 then
                function touch1()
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
                        if self:useBuffItem(id)>0 then
                           do
                              return
                           end
                        end
                        
                        local function callbackUseProc(fn,data)
                            --local retTb=OBJDEF:decode(data)
                            if base:checkServerData(data)==true then
                               --统计使用物品
                               statisticsHelper:useItem(pid,1)
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[pid].name)}),28)
                                self:reloadAndRemenber()
                            end

                        
                        end
                         
                        socketHelper:useProc(id,nil,callbackUseProc)
                    end
                end
                
               local menuItem1 = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",touch1,11,getlocal("use"),22)
                local menu1 = CCMenu:createWithItem(menuItem1);
                menu1:setPosition(ccp(520,40+m_height+60));
                menu1:setTouchPriority(-(self.layerNum-1)*20-2);
                parent:addChild(menu1,3);

           else
                local  function touch1()
                    -- 0604添加tv拖动判断
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        local  function touchBuy()
                            -- 0604添加tv拖动判断
                            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                                if G_checkClickEnable()==false then
                                    do
                                        return
                                    end
                                else
                                    base.setWaitTime=G_getCurDeviceMillTime()
                                end
                                local function callbackUseProc(fn,data)
                                    --local retTb=OBJDEF:decode(data)
                                    if base:checkServerData(data)==true then
                                       --统计购买物品
                                       statisticsHelper:buyItem(pid,propCfg[pid].gemCost,1,propCfg[pid].gemCost)
                                       --统计使用物品
                                       statisticsHelper:useItem(pid,1)

                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[pid].name)}),28)
                                        self:reloadAndRemenber()
                                        --self.tv:reloadData()
                                    end
                        
                                end
                                socketHelper:useProc(id,1,callbackUseProc)
                            end
                        end
                        
                        local function buyGems()
                            -- 0604添加tv拖动判断
                            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                                if G_checkClickEnable()==false then
                                    do
                                        return
                                    end
                                else
                                    base.setWaitTime=G_getCurDeviceMillTime()
                                end
                                vipVoApi:showRechargeDialog(self.layerNum+1)
                            end
                        end
                        local pid="p"..id
                        if playerVo.gems<tonumber(propCfg[pid].gemCost) then
                            local num=tonumber(propCfg[pid].gemCost)-playerVo.gems
                            local smallD=smallDialog:new()
                                 smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(propCfg[pid].gemCost),playerVo.gems,num}),nil,self.layerNum+1)
                        else
                            if self:useBuffItem(id)>0 then
                               do
                                  return
                               end
                            end
                            local smallD=smallDialog:new()
                            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("prop_buy_tip",{propCfg[pid].gemCost,getlocal(propCfg[pid].name)}),nil,self.layerNum+1)
                        end
                    end
                end
                
                local menuItem1 = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",touch1,11,getlocal("buyAndUse"),G_getLS(20,16))
                local menu1 = CCMenu:createWithItem(menuItem1);
                menu1:setPosition(ccp(520,40+m_height+60));
                menu1:setTouchPriority(-(self.layerNum-1)*20-2);
                parent:addChild(menu1,3);
           
           end

end
function isLandStateDialog:reloadAndRemenber()
    if newGuidMgr:isNewGuiding()~=true then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

end
function isLandStateDialog:tick()

    if self.selectedTabIndex==0 then
        local r1P,r2P,r3P,r4P,rGP = buildingVoApi:getResourcePercent();
    
        for k,v in pairs(self.timeLbTab) do

            local timeLb=v
            timeLb=tolua.cast(timeLb,"CCLabelTTF")
            if useItemSlotVoApi:getLeftTimeById(k)==nil then
                self.timeLbTab={}
                self.headTab={}
                self:reloadAndRemenber()
                do
                    return
                end
            end
            local timeStr=useItemSlotVoApi:getLeftTimeById(k)
            if timeLb~=nil then
                timeLb:setString(GetTimeForItemStr(timeStr))
            end
        
        end

        local timerSpriteLv;
        local lbPrNum;
        for k,v in pairs(self.headTab) do
            
            if k~=0 then
              timerSpriteLv = v:getChildByTag(21);
              lbPrNum = v:getChildByTag(30);
              lbPrNum=tolua.cast(lbPrNum,"CCLabelTTF")
              timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
            end
           
           if k==0 then

               
           elseif k==1 then
                
                local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(5)
                if  acCrystalYieldVoApi~=nil and acCrystalYieldVoApi:getAcVo()~=nil and base.serverTime > acCrystalYieldVoApi:getAcVo().st and base.serverTime<acCrystalYieldVoApi:getAcVo().et then
                    lbPrNum:setString(getlocal("produceSpeed",{bspeed}));
                else
                    lbPrNum:setString(getlocal("produceSpeed",{bspeed}));
                end

                
                --local pre = playerVoApi:getR1()/bcapacity*100
                timerSpriteLv:setPercentage(rGP)
                local proLb = timerSpriteLv:getChildByTag(22);
                local tempStr = FormatNumber(playerVoApi:getGold()).."/"..FormatNumber(tonumber(bcapacity))
                 proLb=tolua.cast(proLb,"CCLabelTTF")
                proLb:setString(tempStr)

           elseif k==2 then

                local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(1)
                lbPrNum:setString(getlocal("produceSpeed",{bspeed}));
                
                local pre = playerVoApi:getR1()/bcapacity*100
                timerSpriteLv:setPercentage(r1P)
                local proLb = timerSpriteLv:getChildByTag(22);
                local tempStr = FormatNumber(playerVoApi:getR1()).."/"..FormatNumber(tonumber(bcapacity))
                 proLb=tolua.cast(proLb,"CCLabelTTF")
                proLb:setString(tempStr)
           
           elseif k==3 then

                local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(2)
                lbPrNum:setString(getlocal("produceSpeed",{bspeed}));
                
                local pre = playerVoApi:getR2()/bcapacity*100
                timerSpriteLv:setPercentage(r2P)
                local proLb = timerSpriteLv:getChildByTag(22);
                local tempStr = FormatNumber(playerVoApi:getR2()).."/"..FormatNumber(bcapacity)
                 proLb=tolua.cast(proLb,"CCLabelTTF")
                proLb:setString(tempStr)
                
                
           elseif k==4 then
                local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(3)
                lbPrNum:setString(getlocal("produceSpeed",{bspeed}));
                
                local pre = playerVoApi:getR3()/bcapacity*100
                timerSpriteLv:setPercentage(r3P)
                local proLb = timerSpriteLv:getChildByTag(22);
                local tempStr = FormatNumber(playerVoApi:getR3()).."/"..FormatNumber(bcapacity)
                 proLb=tolua.cast(proLb,"CCLabelTTF")
                proLb:setString(tempStr)

           elseif k==5 then
                local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(4)
                lbPrNum:setString(getlocal("produceSpeed",{bspeed}));
                
                local pre = playerVoApi:getR4()/bcapacity*100
                timerSpriteLv:setPercentage(r4P)
                local proLb = timerSpriteLv:getChildByTag(22);
                local tempStr = FormatNumber(playerVoApi:getR4()).."/"..FormatNumber(bcapacity)
                 proLb=tolua.cast(proLb,"CCLabelTTF")
                proLb:setString(tempStr)
           end
        
        end
    else
        for k,v in pairs(self.timeLbTab2) do

            if useItemSlotVoApi:getLeftTimeById(k)==nil then
                self.timeLbTab={}
                self.headTab={}
                self:reloadAndRemenber()
                do
                    return
                end
            end
            local timeLb=v
            timeLb=tolua.cast(timeLb,"CCLabelTTF")
            
            local timeStr=useItemSlotVoApi:getLeftTimeById(k)
            timeLb:setString(GetTimeForItemStr(timeStr))
        
        end

    end

    -- show()结束，才开始拉数据
    if self.canUpdateTech==true then
        --关卡科技数据，资源产量
        if checkPointVoApi then
            if self.callbackNum<3 then
                local techFlag=checkPointVoApi:getTechFlag()
                if techFlag==-1 then
                    local function challengeRewardlistCallback(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            checkPointVoApi:updateResAddPercent()
                            checkPointVoApi:setTechFlag(1)
                        end
                    end
                    socketHelper:challengeRewardlist(challengeRewardlistCallback)
                    self.callbackNum=self.callbackNum+1
                end
            end
        end
    end
    --关卡科技数据，资源产量(2015.06.15废弃,在show()的moveTo之后申请数据)
    -- if checkPointVoApi then
        -- if self.callbackNum<3 then
            -- local techFlag=checkPointVoApi:getTechFlag()
            -- if techFlag==-1 then
            --     local function challengeRewardlistCallback(fn,data)
            --         local ret,sData=base:checkServerData(data)
            --         if ret==true then
            --             checkPointVoApi:updateResAddPercent()
            --             checkPointVoApi:setTechFlag(1)
            --         end
            --         -- 请求的数据回来之后init
            --         self:resetTab()
            --         self:doUserHandler()
            --         self:initTableView()
            --         self:resetForbidLayer()
            --         -- 数据加载完成后，开门
            --         self:removeDoorSp(0.1)
            --     end
            --     socketHelper:challengeRewardlist(challengeRewardlistCallback)
            --     self.callbackNum=self.callbackNum+1
            -- end
        -- end
    -- end
    
    -- 如果开门等待开始，则openDoorTime为0
    -- if self.openDoorTime ~= -1 then
    --     self.openDoorTime = self.openDoorTime + 1
    --     -- 与通讯超时的面板一起执行
    --     if self.openDoorTime > 11 then
    --         self:close()
    --     end
    -- end
end
function isLandStateDialog:useBuffItem(id,idx)
  local isEnabledUse = 0 --1:已经有小的 覆盖使用 2:已有大的 不能使用 0:直接使用
  local pid = "p"..id
  local buffTb=useItemSlotVoApi:getAllSlots()
  for k,v in pairs(buffTb) do
    local ppid = "p"..k
    if propCfg[ppid].buffType~=nil and propCfg[ppid].buffType<6 and propCfg[pid].buffType==6 then
       if propCfg[ppid].buffLevel<propCfg[pid].buffLevel then
          isEnabledUse=1
          break
       elseif propCfg[ppid].buffLevel>propCfg[pid].buffLevel then
          isEnabledUse=3
          break
       end
    elseif propCfg[ppid].buffType~=nil and propCfg[ppid].buffType==propCfg[pid].buffType then
       if propCfg[ppid].buffLevel<propCfg[pid].buffLevel then
          isEnabledUse=1
          break
       elseif propCfg[ppid].buffLevel>propCfg[pid].buffLevel then
          isEnabledUse=2
          break
       end
    end
  end

  if isEnabledUse==1 then
     local function sure()
       local function callbackUseProc1(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local nameStr=getlocal(propCfg[pid].name)
                local str = getlocal("use_prop_success",{nameStr})
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
                self:refreshBag(idx)
            end

       end
       socketHelper:useProc(id,nil,callbackUseProc1,1)
     end
     local str=""
     local keyTb={[1]="metal",[2]="oil",[3]="silicon",[4]="uranium",[5]="money",[7]="sample_prop_name_12",[8]="sample_prop_name_11",[9]="sample_prop_name_13"}
     for k,v in pairs(buffTb) do
       local ppid = "p"..k
       if propCfg[ppid].buffType<6 and propCfg[pid].buffType==6 then 
          str=str..getlocal(keyTb[propCfg[ppid].buffType])
       elseif propCfg[pid].buffType==propCfg[ppid].buffType then
          str=getlocal(keyTb[propCfg[ppid].buffType])
       end
     end


     smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sure,getlocal("dialog_title_prompt"),getlocal("sureUseItem1",{str}),nil,self.layerNum+1)


  elseif isEnabledUse==2 then
     local function sure()
       
     end
     smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("sureUseItem2"),nil,self.layerNum + 1)
  elseif isEnabledUse==3 then
     local str=""
     local keyTb={[1]="metal",[2]="oil",[3]="silicon",[4]="uranium",[5]="money",[9]="sample_prop_name_13"}
     for k,v in pairs(buffTb) do
       local ppid = "p"..k
       if propCfg[ppid].buffType<6 then 
          str=str..getlocal(keyTb[propCfg[ppid].buffType])
       end
     end
     local function sure()
       
     end
     smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("sureUseItem3",{str}),nil,self.layerNum + 1)

  end
  return isEnabledUse


end

function isLandStateDialog:dispose()
    G_rp("boatImage/newUI2/newUI_store")
    self.expandIdx=nil
    self.islandStateTab=nil
    self.expandHeight=nil
    self.normalHeight=nil
    self.extendSpTag=nil
    self.headTab=nil
    self.protectLabel=nil
    self.callbackNum=0
    self.openDoorTime=nil
    self.canUpdateTech=false
    self=nil
end

-- 重写次方法，则在init的时候不加载数据
-- function isLandStateDialog:loadingData()
--     if self:needDoor()==false then
--         self:resetTab()
--         self:doUserHandler()
--         self:initTableView()
--         self:resetForbidLayer()
--     end
-- end

function isLandStateDialog:removeDoorSp(delayTime)
    if self.doorLayer~= nil then
        if delayTime==nil then
            delayTime = 0
        end
        --上半门向上移除屏幕
        local upDoorSp = tolua.cast(self.doorLayer:getChildByTag(1001),"CCSprite")
        if upDoorSp~=nil then
            -- 门把手
            local hander = tolua.cast(upDoorSp:getChildByTag(1003),"CCSprite")
            local function handerStopFunc()
                if hander then
                    hander:stopAllActions()
                    if littleHelperGuide and littleHelperGuide.isGuiding == true then
                        littleHelperGuide:toNextStep()
                    end
                end
            end
            local moveDelay = CCDelayTime:create(delayTime)
            local callFunc = CCCallFunc:create(handerStopFunc)
            local moveToUp1 = CCMoveTo:create(0.2,ccp(G_VisibleSize.width/2,G_VisibleSize.height-50))
            local moveToUp2 = CCMoveTo:create(0.1,ccp(G_VisibleSize.width/2,G_VisibleSize.height+10))
            local acArr = CCArray:create()
            acArr:addObject(moveDelay)
            acArr:addObject(callFunc)
            acArr:addObject(moveToUp1)
            acArr:addObject(moveToUp2)
            local seq = CCSequence:create(acArr)
            upDoorSp:runAction(seq)
        end
        --下半门向下移除屏幕
        local downDoorSp = tolua.cast(self.doorLayer:getChildByTag(1002),"CCSprite")
        if downDoorSp~=nil then
            local moveDelay = CCDelayTime:create(delayTime)
            local moveToDown1 = CCMoveTo:create(0.2,ccp(G_VisibleSize.width/2,50))
            local moveToDown2 = CCMoveTo:create(0.1,ccp(G_VisibleSize.width/2,20))
            local acArr = CCArray:create()
            acArr:addObject(moveDelay)
            acArr:addObject(moveToDown1)
            acArr:addObject(moveToDown2)
            local seq = CCSequence:create(acArr)
            downDoorSp:runAction(seq)
        end
    end
    -- 停止计时
    self.openDoorTime = -1
end

--显示面板,加效果
function isLandStateDialog:show()
    if self.doorLayer~=nil then
        self.doorLayer:setVisible(true)
    end
    -- if self:needDoor()==true then
    --     -- 开门等待计时开始
    --     self.openDoorTime = 0
    -- end
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        -- moveTo之后调用,判断是否需要请求数据
        -- if self:needDoor()==true then
        --     local function challengeRewardlistCallback(fn,data)
        --         local ret,sData=base:checkServerData(data)
        --         if ret==true then
        --             checkPointVoApi:updateResAddPercent()
        --             checkPointVoApi:setTechFlag(1)
        --         end
        --         -- 请求的数据回来之后init
        --         self:resetTab()
        --         self:doUserHandler()
        --         self:initTableView()
        --         self:resetForbidLayer()
        --         -- 数据加载完成后，开门
        --         self:removeDoorSp(0.1)
        --     end
        --     -- 发送数据请求
        --     socketHelper:challengeRewardlist(challengeRewardlistCallback)
        --     -- self.callbackNum=self.callbackNum+1
        -- else
            if littleHelperGuide and littleHelperGuide.isGuiding == true then
                littleHelperGuide:toNextStep()
            end
        -- end
        --------------------
        if self and self.isCloseing==false then
            if portScene.clayer~=nil then
                if sceneController.curIndex==0 then
                    portScene:setHide()
                elseif sceneController.curIndex==1 then
                    mainLandScene:setHide()
                elseif sceneController.curIndex==2 then
                    worldScene:setHide()
                end
                mainUI:setHide()
                self:getDataByType() --只有Email使用这个方法
            end
        end
        base:cancleWait()
        self.canUpdateTech = true
        -- self:removeDoorSp()
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local delay = CCDelayTime:create(0.05)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(delay)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

-- function isLandStateDialog:needDoor()
--     local techFlag=checkPointVoApi:getTechFlag()
--     if techFlag==-1 then
--         return true
--     else
--         return false
--     end
-- end

