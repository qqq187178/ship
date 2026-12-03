shopDialog=commonDialog:new()

function shopDialog:new(layerNum,isGuide)
    local nc=commonDialog:new()
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.shoptabItem={}
    self.shoptabItemType1={}
    self.shoptabItemType2={}
    self.shoptabItemType3={}

    self.platShopItem={}
    self.platShopItemType1={}
    self.platShopItemType2={}
    self.platShopItemType3={}
    self.layerNum=layerNum
    self.isGuide=isGuide

    self.numTb={}

    self.cellHight=nil
    self.addBtn=nil
    if G_isPressedPkg()==false then
      CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    else
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/rechargeNewUI.plist")
    return nc
end

--设置或修改每个Tab页签
function shopDialog:resetTab()

    local index=0
    local posTb
    if(#self.allTabs==2)then
        posTb={self.allTabs[1]:getContentSize().width/2+20,self.allTabs[1]:getContentSize().width/2+24+self.allTabs[1]:getContentSize().width}
    elseif(#self.allTabs==3)then
        posTb={119,320,521}
    end
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(posTb[k],self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    local indexSub=0
    for k,v in pairs(self.allSubTabs) do
         local  tabBtnItem=v

         if indexSub==0 then
         tabBtnItem:setPosition(100,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif indexSub==1 then
         tabBtnItem:setPosition(248,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif indexSub==2 then
         tabBtnItem:setPosition(394,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif indexSub==3 then
         tabBtnItem:setPosition(540,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         end
         if indexSub==self.selectedSubTabIndex then
             tabBtnItem:setEnabled(false)
         end
         indexSub=indexSub+1
    end
    self.selectedSubTabIndex=10
end
--设置对话框里的tableView
function shopDialog:initTableView()
  self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-55))
  self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,G_VisibleSize.height-150))
    local function callBack(...)
       return self:eventHandler(...)
    end
    self.shoptabItem = shopVoApi:getShopItemTb()[2]
    self.shoptabItemType1=shopVoApi:getShopItemTb()[1]
    self.shoptabItemType2=shopVoApi:getShopItemTb()[3]
    self.shoptabItemType3=shopVoApi:getShopItemTb()[4]

    self.type1Num=SizeOfTable(self.shoptabItem)
    self.type2Num=SizeOfTable(self.shoptabItemType1)
    self.type3Num=SizeOfTable(self.shoptabItemType2)
    self.type4Num=SizeOfTable(self.shoptabItemType3)
    --[[self.platShopItem=shopVoApi:getPlatShopItemTb()[2]
    self.platShopItemType1=shopVoApi:getPlatShopItemTb()[1]
    self.platShopItemType2=shopVoApi:getPlatShopItemTb()[3]
    self.platShopItemType3=shopVoApi:getPlatShopItemTb()[4]--]]

    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-155),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(25,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

  if self.isGuide==true then
        -- G_addFlicker(self.bgLayer,4.3,4.3,ccp(530,G_VisibleSizeHeight-350))
  end    

  self:tabSubClick(self.selectedSubTabIndex)  
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function shopDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
      if self.selectedTabIndex==0 then
            local num
       
            if self.selectedSubTabIndex==10 then
            num = self.type1Num
            elseif self.selectedSubTabIndex==11 then
            num = self.type2Num
            elseif self.selectedSubTabIndex==12 then
            num = self.type3Num
            elseif self.selectedSubTabIndex==13 then
            num = self.type4Num
            end
            return num
       end

   elseif fn=="tableCellSizeForIndex" then
       local tmpSize
       self.cellHight = 260
       if G_getCurChoseLanguage() == "cn" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage()=="ja" then
           self.cellHight = 180
       end
         tmpSize=CCSizeMake(400,self.cellHight)
       return  tmpSize
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
       local function delayshow()
          if self and self.bgLayer then
             local rect = CCRect(0, 0, 50, 50);
             local capInSet = CCRect(285, 100, 10, 5);
             local function cellClick(hd,fn,idx)
              --   return self:cellClick(idx)
             end
             local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("bagItemBg.png",capInSet,cellClick)
             backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50, self.cellHight-4))
             backSprie:ignoreAnchorPointForPosition(false);
             backSprie:setAnchorPoint(ccp(0,0));
             backSprie:setTag(1000+idx)
             backSprie:setIsSallow(false)
             backSprie:setTouchPriority(-(self.layerNum-1)*20-2)

             local tabItem ;
            if self.selectedTabIndex==0 then
                 local tabItem
                  if self.selectedSubTabIndex==10 then
                  tabItem = self.shoptabItem
                  elseif self.selectedSubTabIndex==11 then
                  tabItem = self.shoptabItemType1
                  elseif self.selectedSubTabIndex==12 then
                  tabItem = self.shoptabItemType2
                  elseif self.selectedSubTabIndex==13 then
                  tabItem = self.shoptabItemType3
                  end
                 
                 local lbName=GetTTFLabelWrap(getlocal(tabItem[idx+1].name),G_t4,CCSizeMake(26*15,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                 -- lbName:setColor(G_textColor)
                 lbName:setPosition(150-10,self.cellHight-40-20-10)
                 lbName:setAnchorPoint(ccp(0,0));
                 cell:addChild(lbName,2)

                 local pid="p"..tabItem[idx+1].sid
                 -- local sprite = CCSprite:createWithSpriteFrameName(tabItem[idx+1].icon);
                 local sprite
                 if pid=="p56" or pid == "p4003" or pid == "p4004"  or pid == "p4005" or pid == "p4006" then
                      sprite = GetBgIcon(tabItem[idx+1].icon,nil,nil,70,100)
                 elseif pid=="p57" or pid=="p19" or pid == "p3308" then
                      sprite = GetBgIcon(tabItem[idx+1].icon,nil,nil,80,100)
                 elseif pid=="p3001" or pid == "p3002" or pid == "p3003"  or pid == "p3004" or pid=="p3005" or pid=="p4853" or pid=="p4854" then
						          if pid=="p4853" or pid=="p4854" then
							            sprite = GetBgIcon(tabItem[idx+1].icon,nil,tabItem[idx+1].iconbg,80,100)
						          else
                          sprite = GetBgIcon(tabItem[idx+1].icon,nil,nil,80,100)
                      end
                 else
                      sprite = CCSprite:createWithSpriteFrameName(tabItem[idx+1].icon)
                 end
                 local prop=propCfg[pid]

                 if (prop and prop.iconsg~=nil) then
                    local addSp = CCSprite:createWithSpriteFrameName(prop.iconsg)
                    if addSp then
                        addSp:setAnchorPoint(ccp(0.5,0.5))
                        addSp:setPosition(getCenterPoint(sprite))
                        sprite:addChild(addSp)
                    end
                 end

                 if prop and prop.addNum and prop.addNum>0 then
                      local addNumPic = "addnum_"..prop.addNum..".png"
                      local addNumBgPic = ""
                      if prop.iconbg=="equipBg_green.png" then
                          addNumBgPic="addnum_green.png"
                      elseif prop.iconbg=="equipBg_blue.png" then
                          addNumBgPic="addnum_blue.png"
                      elseif prop.iconbg=="equipBg_purple.png" then
                          addNumBgPic="addnum_purple.png"
                      elseif prop.iconbg=="equipBg_orange.png" then
                          addNumBgPic="addnum_orange.png"
                      end                    
                      -- print("----dmj----addNumPic:"..addNumPic.."---addNumBgPic:"..addNumBgPic.."---prop.addNum:"..prop.addNum)
                      local addNumBgSp=CCSprite:createWithSpriteFrameName(addNumBgPic)
                      addNumBgSp:setPosition(ccp(addNumBgSp:getContentSize().width/2+5,100-addNumBgSp:getContentSize().height/2-8))
                      sprite:addChild(addNumBgSp)
                      local addNumSp=CCSprite:createWithSpriteFrameName(addNumPic)
                      addNumSp:setPosition(getCenterPoint(addNumBgSp))
                      addNumBgSp:addChild(addNumSp)
                 end
                 sprite:setAnchorPoint(ccp(0,0.5));
                 sprite:setPosition(20,self.cellHight/2)
                 if sprite and sprite:getContentSize().width>100 then
                      sprite:setScale(100/sprite:getContentSize().width)
                 end
                 cell:addChild(sprite,2)
                 
                 local labelSize = CCSizeMake(270, self.cellHight-60);
                 local lbDescription=GetTTFLabelWrap(getlocal(tabItem[idx+1].description),G_t6,labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                 lbDescription:setPosition(150-10,(self.cellHight-60)/2+15+55)
                 lbDescription:setAnchorPoint(ccp(0,1));
                 cell:addChild(lbDescription,2)
                 
                 local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png");

                  gemIcon:setPosition(ccp(480,100+10));
                  cell:addChild(gemIcon,2)

                 local lbPrice=GetTTFLabel(tabItem[idx+1].gemCost,G_t11)
                 lbPrice:setPosition(560-30-35,100+10)
                 lbPrice:setAnchorPoint(ccp(0,0.5));
                 cell:addChild(lbPrice,2)
                  
                  local activeName
                  if(acMedalVoApi and activityVoApi:isStart(acMedalVoApi:getAcVo()) and pid=="p1")then
                    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                    spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
                    spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
                    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
                    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
                    local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
                    lineSp:setAnchorPoint(ccp(0.5,0.5))
                    lineSp:setPosition(ccp(560-30-35+lbPrice:getContentSize().width/2-10,100+10))
                    cell:addChild(lineSp,2)
                    lineSp:setColor(G_ColorRed)
                    lineSp:setScaleX(1.3)

                    local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
                    gemIcon:setPosition(ccp(480,100+10+30));
                    cell:addChild(gemIcon,2)

                    local lbPrice=GetTTFLabel(math.floor(tabItem[idx+1].gemCost*acMedalVoApi:getAcVo().discount),G_t11)
                    lbPrice:setPosition(560-30-35,100+10+30)
                    lbPrice:setAnchorPoint(ccp(0,0.5));
                    cell:addChild(lbPrice,2)

                    activeName="medal"
                  end
                  
                  local function touch1(tag,buyNum)
                      local pid="p"..tag
                      local prop2=propCfg[pid]
                      local function touchBuy()
                          local function callbackBuyprop(fn,data)
                              if base:checkServerData(data)==true then
                                  --统计购买物品
                                  statisticsHelper:buyItem(pid,prop2.gemCost,buyNum,prop2.gemCost)
                                  smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{getlocal(prop2.name)}),28)
                              end

                          end
                          socketHelper:buyProc(tag,callbackBuyprop,buyNum,activeName)
                      end
                       
                      local function buyGems()
                          if G_checkClickEnable()==false then
                              do
                                  return
                              end
                          end
                          vipVoApi:showRechargeDialog(self.layerNum+1)
                      end

                      
                      local totalCost = tonumber(prop2.gemCost) * buyNum
                      if(acMedalVoApi and activityVoApi:isStart(acMedalVoApi:getAcVo()) and pid=="p1")then
                        totalCost = totalCost*acMedalVoApi:getAcVo().discount
                      end
                      if playerVo.gems<totalCost then
                          local num=totalCost - playerVo.gems
                          local smallD=smallDialog:new()
                          smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{totalCost,playerVo.gems,num}),nil,self.layerNum+1)
                      else
                          local smallD=smallDialog:new()
                          smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_limitdiscount_buyPropTip",{totalCost,buyNum,getlocal(prop2.name)}),nil,self.layerNum+1)
                      end
                  end

                  local function buyProp(tag,object)
                      if self.tv:getIsScrolled()==true then
                          return
                      end
                      self:removeGuied()

                      PlayEffect(audioCfg.mouseClick)
                      local function buyNumProps(num)
                          touch1(tag,num)
                      end
                      if base.youhuaSwitch == 1 then
                        local pid="p"..tag
                        local prop1=propCfg[pid]
                        
                        local itemData={p={}}
                        itemData.p[pid]=1
                        local itemTb=FormatItem(itemData,false)
                        local costTb = {}
                        costTb["gem"] =prop1.gemCost
                        -- smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,itemTb[1],costTb,buyNumProps,99)
                        smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1,itemTb[1],costTb,buyNumProps,99)
                      else
                        buyNumProps(1)
                      end
                  end
                  
                  local btnSize=30
                    if G_getCurChoseLanguage()=="ru" then
                        btnSize=25
                    end
                  local menuItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",buyProp,tabItem[idx+1].sid,getlocal("buy"),G_midBtnSize)
                  --menuItem:setPosition(ccp(500,40))
                  menuItem:setScale(0.9)
                  menuItem:setEnabled(true);
                  local menu3=CCMenu:createWithItem(menuItem);
                  menu3:setPosition(ccp(500,40+10))
                  menu3:setTouchPriority(-(self.layerNum-1)*20-2);
                  cell:addChild(menu3,6)
                  local btnTb={}
                  table.insert(btnTb,{name=getlocal("buy"),tag=tabItem[idx+1].sid,callback=buyProp})
                  local isShow=propCfg[pid].isShow
                  if isShow and isShow==1 then
                  -- if false then
                    local function  showDisplayDialog()
                        if self.tv:getIsScrolled()==true then
                            return
                        end
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)

                        local sbReward = G_rewardFromPropCfg(pid)
                        local titleStr=getlocal(propCfg[pid].name)
                        local desStr
                        local random = propCfg[pid].isRandom
                        if random and random==1 then
                          desStr=getlocal("database_des1")
                        elseif random and random==0 then
                          desStr=getlocal("database_des2")
                        else
                          desStr=getlocal("database_des3")
                        end
                        bagVoApi:showPropDisplaySmallDialog(self.layerNum+1,sbReward,titleStr,desStr,btnTb)
                     end
                     local touchSp=LuaCCSprite:createWithSpriteFrameName("datebaseShow1.png",showDisplayDialog)
                     touchSp:setTouchPriority(-(self.layerNum-1)*20-2);
                     touchSp:setScale(100/touchSp:getContentSize().width)
                     touchSp:setAnchorPoint(ccp(0,0.5));
                     touchSp:setPosition(20,self.cellHight/2)
                     touchSp:setOpacity(0)
                     cell:addChild(touchSp,2)

                     local fangdajinSp=CCSprite:createWithSpriteFrameName("datebaseShow2.png")
                     fangdajinSp:setAnchorPoint(ccp(1,0))
                     fangdajinSp:setPosition(touchSp:getContentSize().width-5,5)
                     -- touchSp:setOpacity(0)
                     touchSp:addChild(fangdajinSp,2)
                  end
              end
              backSprie:setPosition(ccp(0,0))
              cell:addChild(backSprie,1)
            end
        end
        if idx<=4 then
          delayshow()
        else
          local dly=CCDelayTime:create((idx+1)*0.1)
          local callFunc=CCCallFunc:create(delayshow)
          local seq=CCSequence:createWithTwoActions(dly,callFunc)
          cell:runAction(seq)
        end
        

        return cell
    elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
        G_removeFlicker(self.bgLayer)
   elseif fn=="ccTouchEnded"  then
       
   end
end
function shopDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_ColorWhite)
            tabBtnLabel:setColor(G_tabTitleColorSelected)
         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_TabLBColorGreen)
            tabBtnLabel:setColor(G_tabTitleColorUnselected)
         end
    end
end

--点击tab页签 idx:索引
function shopDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    self:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            
            
         else
            v:setEnabled(true)
         end
    end
    if  self.selectedTabIndex~=1 then
        self:removeGuied()
    end
    self:doUserHandler()
    self.tv:reloadData()

end
--点击subTab页签 idx:索引
function shopDialog:tabSubClick(idx)


        for k,v in pairs(self.allSubTabs) do
             if v:getTag()==idx then
             
                v:setEnabled(false)
                self.selectedSubTabIndex=idx
                local tabBtnItem = v
                local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(32),"CCLabelTTF")
                tabBtnLabel:setColor(G_subTabTitleColorSelected)
                
             else
                v:setEnabled(true)
                local tabBtnItem = v
                local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(32),"CCLabelTTF")
                tabBtnLabel:setColor(G_subTabTitleColorUnselected)
             end
        end
   self:removeGuied()
        self:doUserHandler()
        self.tv:reloadData()
end

--用户处理特殊需求,没有可以不写此方法
function shopDialog:doUserHandler()

end



--点击了cell或cell上某个按钮
function shopDialog:cellClick(idx)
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

function shopDialog:removeGuied()

        G_removeFlicker(self.bgLayer)
    self.isGuide=2;
end

function shopDialog:dispose()
    self.__index=nil
    self.leftBtn=nil
    for k,v in pairs(self.expandIdx) do
        v=nil
    end
    self.expandIdx=nil
    for k,v in pairs(self.shoptabItem) do
        v=nil
    end
    self.shoptabItem=nil
    for k,v in pairs(self.shoptabItemType1) do
        v=nil
    end
    self.shoptabItemType1=nil
    
    for k,v in pairs(self.shoptabItemType2) do
        v=nil
    end
    self.shoptabItemType2=nil
    
    for k,v in pairs(self.shoptabItemType3) do
        v=nil
    end
    self.shoptabItemType3=nil
    
    
    self.cellHight=nil
    self=nil

    if G_isPressedPkg()==false then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKeyForce("public/accessoryImage.pvr.ccz")
    else
    end
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/rechargeNewUI.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newUI_image/newUI_shop_design_image/newUI_shop_design_1.jpg")
end