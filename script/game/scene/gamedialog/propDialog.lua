propDialog=commonDialog:new()

function propDialog:new(layerNum,isGuide)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    
    self.shoptabItemBag={}
    self.shoptabItemBagType1={}
    self.shoptabItemBagType2={}
    self.shoptabItemBagType3={}
    self.shoptabItemBagType4={}

    self.shopTabItemNum = {0,0,0,0,0}

    self.newMarkPosTb={{},{},{},{}}
    self.tabViewed={}
    self.tabNewMark={}

    self.layerNum=layerNum
    self.isGuide=isGuide

    self.cellHight=nil
    self.addBtn=nil

    bagVoApi:setItemNewMark()
    if G_isPressedPkg()==false then
      CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    else
    end
    -- 加载将领头像是因为有激活将领头像的道具
    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/mibaoImage.plist")

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/rechargeNewUI.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/reportandchatimage.plist")

    --内政官
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinister.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon3.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon4.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon5.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon6.plist")
  
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    G_ap("public/acFhjtb/acFhjtbImages")
    G_ap("public/dockRefit/dockRefitImage2")
    G_ap("public/newBag")

    return nc
end

--设置或修改每个Tab页签
function propDialog:resetTab()
    local index=0
    local posTb = {}
    posTb[1] = 5+144*0.5
    posTb[2] = posTb[1]+146
    posTb[3] = posTb[2]+146
    posTb[4] = posTb[3]+146
    posTb[5] = posTb[4]+73+25+2

    local indexSub=0
    local btnY = self.bgSize.height-62/2-80
    for k,v in pairs(self.allSubTabs) do
         local  tabBtnItem=v

         tabBtnItem:setPosition(posTb[indexSub+1],btnY)
         if indexSub==self.selectedSubTabIndex then
             tabBtnItem:setEnabled(false)
         end
         indexSub=indexSub+1
         self.tabNewMark[k] = G_addSp(tabBtnItem, ccp(0,G_getH(tabBtnItem)), "propDialog_new.png", {anchorCcp=ccp(0,1)})
    end
    -- self:removeTabNewMark()
    self.selectedSubTabIndex=10

    local function searchFun()
        self.selectedSubTabIndex=14
        self:createSearchPage()
    end
    self.searchBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(posTb[5],btnY), "", "newBag_searchBtn.png", "newBag_searchBtn.png", searchFun, {anchorCcp=ccp(0.5,0.5), touchNum=4})
end

function propDialog:updateSubTabs(tabBtnItem,index)
    local indexSub=0
    for k,v in pairs(self.allSubTabs) do
        local  tabBtnItem=v
        local show = 0
        if indexSub==0 then
            show = SizeOfTable(self.shoptabItemBag)
        elseif indexSub==1 then
            show = SizeOfTable(self.shoptabItemBagType1)
        elseif indexSub==2 then
            show = SizeOfTable(self.shoptabItemBagType2)
        elseif indexSub==3 then
            show = SizeOfTable(self.shoptabItemBagType3)
        end
        -- 获取本地物品数量
        local propLocalNum = bagVoApi:getLocalPropNum(indexSub+1)
        if (show - propLocalNum)>0 then
            show = show - propLocalNum
        else
            show = 0
        end
        self:setRedIcon(tabBtnItem,show)
        indexSub=indexSub+1
    end
end

function propDialog:setRedIcon(tabBtnItem,newsNum)
  if tabBtnItem ~= nil then

    local icon = tabBtnItem:getChildByTag(1101)
    if newsNum==nil then
        newsNum = 0
    end
    if newsNum>0 then
      if icon ~= nil then
        icon:setVisible(true)
        local newsNumLabel = tolua.cast(icon:getChildByTag(1102),"CCLabelTTF")
        if newsNumLabel then
            newsNumLabel:setString(tostring(newsNum))
        end
    elseif false then
        -- 小红点的宽
        local iconWidth = 30
        -- 小红点的高
        local iconHeight = 30
        local numHeight=25
        local newsNumLabel = GetTTFLabel("0",numHeight)
        if newsNum then
            newsNumLabel:setString(tostring(newsNum))
        end
        newsNumLabel:setTag(1102)
        if newsNumLabel:getContentSize().width+10>iconWidth then
            iconWidth=newsNumLabel:getContentSize().width+10
        end
        newsNumLabel:setPosition(ccp(iconWidth/2,iconHeight/2))
        local capInSet = CCRect(17, 17, 1, 1)
        local function touchClick()
        end
        local icon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet,touchClick)
        icon:setContentSize(CCSizeMake(iconWidth,iconHeight))
        icon:setAnchorPoint(ccp(1,0))
        icon:addChild(newsNumLabel,1)
        newsNumLabel:setColor(G_ColorWhite)
        local w = tabBtnItem:getContentSize().width
        local h = tabBtnItem:getContentSize().height
        icon:setPosition(ccp(w + 10,h - 20))
        icon:setTag(1101)
        tabBtnItem:addChild(icon)
      end
    else
      if icon ~= nil then
        icon:setVisible(false)
      end
    end

    --旧的提示图标弃用
    if icon ~= nil then
        icon:setOpacity(0)
        icon:setVisible(false)
    end
  end
end

function propDialog:hideAllIcons()
  for k,v in pairs(self.allSubTabs) do
       self:setRedIcon(v,0)
  end
end

--设置对话框里的tableView
function propDialog:initTableView()
    self.newMarkPosTb={{},{},{},{}}
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
  self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-55))
  self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,G_VisibleSize.height-150))

  base:addNeedRefresh(self)
   
    local function callBack(...)
       return self:eventHandler(...)
    end
    
    self:refreshShopBagItems()

    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-160),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    self:updateSubTabs() 

    -- 加载内政官相关的数据
    if heroMinisterVoApi:isOpen() then
        heroMinisterVoApi:getInitData()
    end

    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            self:refreshBag()
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("prop.dialog.useProp",self.dialogListener)

    if G_getCache("hcgc_task_guid9")=="true" then
        hcgcGuide:toNextStep(9, 2, "hcgc_task_guid9")
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function propDialog:eventHandler(handler,fn,idx,cel)
    local cellH = 180
    local addH = 250
    if fn=="numberOfCellsInTableView" then 
        -- local tabItem
        -- if self.selectedSubTabIndex==10 then
        --     tabItem = self.shoptabItemBag
        -- elseif self.selectedSubTabIndex==11 then
        --     tabItem = self.shoptabItemBagType1
        -- elseif self.selectedSubTabIndex==12 then
        --     tabItem = self.shoptabItemBagType2
        -- elseif self.selectedSubTabIndex==13 then
        --     tabItem = self.shoptabItemBagType3
        -- elseif self.selectedSubTabIndex==14 then
        --     tabItem = self.shoptabItemBagType4
        -- end
        local hNum = math.ceil(self.shopTabItemNum[self.selectedSubTabIndex-10+1]/4)
        if self.selectIdx then
            hNum = hNum + 1
        end
       return hNum
    elseif fn=="tableCellSizeForIndex" then
        if self.selectIdx and math.floor((self.selectIdx-1)/4)+1==idx then
            return  CCSizeMake(G_SW, addH)
        end
        return  CCSizeMake(G_SW, cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        self:tabHaveNewItem()
        if self.selectIdx then
            local curHNum = math.floor((self.selectIdx-1)/4)+1
            if curHNum==idx then
                self:createDetail(cell, self.clkInfo)
                return cell
            elseif curHNum>idx then
                -- idx = idx+1
            elseif curHNum<idx then
                idx = idx-1
            end
        end

        local tabItem
        if self.selectedSubTabIndex==10 then
            tabItem = self.shoptabItemBag
        elseif self.selectedSubTabIndex==11 then
            tabItem = self.shoptabItemBagType1
        elseif self.selectedSubTabIndex==12 then
            tabItem = self.shoptabItemBagType2
        elseif self.selectedSubTabIndex==13 then
            tabItem = self.shoptabItemBagType3
        elseif self.selectedSubTabIndex==14 then
            tabItem = self.shoptabItemBagType4
        end

        self.tabViewed[self.selectedSubTabIndex-9]=true

        local posXMap = {}
        posXMap[1] = 11 + 148*0.5
        posXMap[2] = posXMap[1] + 148 +9
        posXMap[3] = posXMap[2] + 148 +9
        posXMap[4] = posXMap[3] + 148 +9

        local starIdx = idx*4
        for i=starIdx+1,starIdx+4 do
            local posX = posXMap[i-starIdx]
            if tabItem[i] then
                local m_index = tabItem[i].id
                local pid="p"..m_index

                local name,desc
                local itemCfg = propCfg[pid]
                if propCfg[pid].useGetRebate then
                    local mPrice,gold,mType = G_getPriceBySection(propCfg[pid].useGetRebate[1])
                    local priceStr =getlocal("buyGemsPrice2",{mType,mPrice})
                    if G_isKakao()==true then
                        priceStr =getlocal("buyGemsPrice2",{mPrice,mType})
                    end
                    name=getlocal("ac_nyx_prop_name",{priceStr})
                    desc=getlocal("ac_nyx_prop_desc",{propCfg[pid].useGetRebate[2] * 100})
                else
                    name=getlocal(propCfg[pid].name)
                    desc=getlocal(propCfg[pid].description)
                end

                local cellBg = G_addSp(cell, ccp(posX,cellH),"newBag_cellBkg.png", {anchorCcp = ccp(0.5, 1), childNum = 1, layerNum = self.layerNum, touchNum = 2, callFun=function()
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if self.selectIdx == i then
                            self.selectIdx = nil
                        else
                            self.selectIdx = i
                        end
                        
                        --展开了
                        self.clkInfo = {x=posX, y=addH, cfg=itemCfg, name=name, desc=desc, idx=i-1, clkIdx=i-starIdx, tabItem=tabItem, oneItem=tabItem[i]}

                        local recordPoint=self.tv:getRecordPoint()
                        self.tv:reloadData()
                        if idx>2 then
                            self.tv:recoverToRecordPoint(recordPoint)
                        end
                    end
                end, tag=1000+i})

                --选中的框
                if self.selectIdx==i then
                    G_addScale9Sp(cell, ccp(posX,cellH), "newBag_select.png", CCRect(17, 17, 1, 1), CCSizeMake(152, 181),{anchorCcp = ccp(0.5, 1), childNum = 3})
                end

                --道具背景
                local namePos = ccp(G_getW(cellBg) * 0.5, G_getH(cellBg) - 19)
                --道具名字 
                local lbName = G_addWrapLb(cellBg, namePos, G_getPointStr(name,G_getLS(280,150),G_getLS(18, 16)), G_getLS(18, 16) , 140 , { lbType = "center", anchorCcp = ccp(0.5, 0.5), bold = true, lbTypeV="center", childNum = 2, fColor = nil })
                --拥有数量
                local numPos = ccp(G_getW(cellBg) * 0.5, 20 )
                local lbNum = G_addWrapLb(cellBg, numPos, getlocal("propOwned")..tabItem[i].num, 20 , 290, 
                                    { lbType = "center",  childNum = 2, anchorCcp = ccp(0.5, 0.5), fColor=ccc3(253,255,166)})
                local iconPos = ccp(G_getW(cellBg) * 0.5, G_getH(cellBg) * 0.5 - 5)
                local sprite
                if propCfg[pid].useGetImage then
                    local propData={p={}}
                    propData.p[pid]=0
                    local item = FormatItem(propData)[1]
                    sprite=G_getItemIcon(item,90)
                else
                    sprite=bagVoApi:getItemIcon(pid,90)
                end
                sprite:setAnchorPoint(ccp(0.5,0.5));
                sprite:setPosition(iconPos)
                cellBg:addChild(sprite,2)

                local newMark = G_addSp(cellBg, ccp(iconPos.x-45, iconPos.y+45), "propDialog_new.png", {anchorCcp=ccp(0,1),tag=965965,childNum=9})
                if bagVoApi:getItemNewMark(pid) == false then
                    newMark:setVisible(false)
                end

                local isShow=propCfg[pid].isShow
                if isShow and isShow==1 then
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

                      local sbReward = G_rewardFromPropCfg(pid,true)
                      local titleStr=getlocal(propCfg[pid].name)
                      local desStr
                      local random = propCfg[pid].isRandom
                      local isNewRandom = propCfg[pid].isNewRandom
                      if isNewRandom and isNewRandom == 1 then
                        desStr=getlocal("database_des1")
                      elseif random and random==1 then
                        desStr=getlocal("database_des1")
                      elseif random and random==0 then
                        desStr=getlocal("database_des2")
                      else
                        desStr=getlocal("database_des3")
                      end
                      bagVoApi:showPropDisplaySmallDialog(self.layerNum+1,sbReward,titleStr,desStr,btnTb)
                  end
                  local touchSp=LuaCCSprite:createWithSpriteFrameName("datebaseShow1.png",showDisplayDialog)
                  touchSp:setTouchPriority(-(self.layerNum-1)*20-3);
                  -- touchSp:setScale(90/touchSp:getContentSize().width)
                  touchSp:setAnchorPoint(ccp(1,0));
                  touchSp:setPosition(iconPos.x+45,iconPos.y-45)
                  touchSp:setOpacity(0)
                  cellBg:addChild(touchSp,2)

                  local fangdajinSp=CCSprite:createWithSpriteFrameName("datebaseShow3.png")
                  fangdajinSp:setAnchorPoint(ccp(1,0))
                  fangdajinSp:setPosition(touchSp:getContentSize().width-5,5)
                  -- touchSp:setOpacity(0)
                  touchSp:addChild(fangdajinSp,2)
                end
            end
        end

        -- self:removeItemNewMark()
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

--创建介绍框
function propDialog:createDetail(parent, clkInfo)
    local pos = ccp(clkInfo.x, clkInfo.y) 
    local detailNode = CCNode:create()
    parent:addChild(detailNode, 1)
    --一个箭头 
    local arrSp = G_addSp(detailNode, pos,"newBag_arrow.png", 
                            {anchorCcp = ccp(0.5, 1), zorder = 1})
    pos.y = pos.y - G_getH(arrSp) + 2
    pos.x = pos.x - clkInfo.clkIdx*157 + 390

    --描述的底框
    local desSp = G_addScale9Sp(detailNode, pos, "newBag_descBkg.png",
                CCRect(300, 100, 1, 1), CCSizeMake(620, 210),
                 {anchorCcp=ccp(0.5, 1)} )
    --名字
    local nameX = 25
    local nameY = G_getH(desSp) - 25
    local lbName = G_addWrapLb(desSp, ccp(nameX, nameY) , clkInfo.name, G_getLS(23, 22) , G_getW(desSp) - nameX * 2, 
                                { lbType = "left", anchorCcp = ccp(0, 1), bold = true, fColor = nil }) 
    --描述
    G_addWrapLb(desSp, ccp(nameX, nameY-46) , clkInfo.desc, G_getLS(22, 20) , G_getW(desSp) - nameX*2, 
                                { lbType = "left", anchorCcp = ccp(0, 1) }) 

    local pid = "p"..clkInfo.cfg.sid
    local tabItem = clkInfo.tabItem
    local idx = clkInfo.idx
    local function usePropsCallback(tag,object,num,refreshSkin)
        --间谍雷达
        if self:useBuffItem(tag,idx,true,num)>0 then
            do return end
        end
        if tag==15 then
            local function baseChangeother()
                if SizeOfTable(attackTankSoltVoApi:getAllAttackTankSlots())>0 then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("randomMoveIslandError1"),nil,self.layerNum+1)
                    do
                        return
                    end
                end
                if helpDefendVoApi:isHasArrive() then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage2007"),nil,self.layerNum+1)
                    do
                        return
                    end
                end
                local function callbackUseProc(fn,data)
                    --local retTb=OBJDEF:decode(data)
                    if base:checkServerData(data)==true then
                        --统计使用物品
                        if num and num>1 then
                            statisticsHelper:useItem("p15",num)
                        else
                            statisticsHelper:useItem("p15",1)
                        end
                        enemyVoApi:deleteEnemy(playerVo.oldmapx,playerVo.oldmapy)
                        worldScene:changeBaseRandom(playerVo.oldmapx,playerVo.oldmapy,playerVoApi:getMapX(),playerVoApi:getMapY())
                        if G_getBHVersion() == 2 then
                            local xitu={u={gold=10000,index=1}}
                            local xituTab=FormatItem(xitu)
                            G_showRewardTip(xituTab)
                        else
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("promptIslandMove",{playerVoApi:getMapX(),playerVoApi:getMapY()}),28)
                        end
                        self:refreshBag(idx)
                        helpDefendVoApi:clear()--清空协防
                        eventDispatcher:dispatchEvent("user.basemove")
                        -- 清楚附近据点的信息
                        nearSearchVoApi:clearNearTb()
                    end
                end
                socketHelper:baseChange(callbackUseProc)
                if invaderVoApi and invaderVoApi:isOpen() > 0 then
                    -- print("~~~~~~~~~国土保卫战期间迁城消耗的道具数量：",1)
                    local events = {invader_3={type=1,value=1}}
                    statisticsHelper:behaviorEvents(events)
                    statisticsHelper:behaviorEvents({},1,1,"invader_3")
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),baseChangeother,getlocal("dialog_title_prompt"),getlocal("randomMoveIsland"),nil,self.layerNum+1)
        elseif tag==56 or tag == 406 then
            local needGems=0
            if propCfg[pid] and propCfg[pid].useConsume and SizeOfTable(propCfg[pid].useConsume)>0 then
                local useConsume=propCfg[pid].useConsume
                for k,v in pairs(useConsume) do
                    if v and SizeOfTable(v)>0 then
                        local num=tonumber(v[2])
                        local costPid=tonumber(v[1]) or tonumber(RemoveFirstChar(v[1]))
                        local hasNum=bagVoApi:getItemNumId(costPid)
                        if hasNum<num and propCfg[v[1]] and propCfg[v[1]].gemCost then
                            needGems=needGems+propCfg[v[1]].gemCost*(num-hasNum)
                        end
                    end
                end
            end
            local function callbackUseProc1(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    --统计使用物品
                    statisticsHelper:useItem(pid,1)
                    if needGems==0 and propCfg[pid] and propCfg[pid].useConsume and SizeOfTable(propCfg[pid].useConsume)>0 then
                        local useConsume=propCfg[pid].useConsume
                        for k,v in pairs(useConsume) do
                            if v and v[2] then
                                statisticsHelper:useItem(v[1],tonumber(v[2]))
                            end
                        end
                    end
                    if tag == 406 then -- 使用模糊不清的藏宝图获得完整的藏宝图
                        local str = getlocal("getPropSuccess")
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
                    elseif sData.data and sData.data.reward then
                        local reward=FormatItem(sData.data.reward,false)
                        G_showRewardTip(reward)
                    end
                    self:refreshBag(idx)
                end
            end
            if needGems>0 then
                if needGems>playerVoApi:getGems() then
                    GemsNotEnoughDialog(nil,nil,needGems-playerVoApi:getGems(),self.layerNum+1,needGems)
                else
                    local function usePropHandler(tag1,object)
                        PlayEffect(audioCfg.mouseClick)
                        socketHelper:useProc(tag,nil,callbackUseProc1,1)
                    end
                    if tag == 56 then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),usePropHandler,getlocal("dialog_title_prompt"),getlocal("use_prop_cost",{needGems}),nil,self.layerNum+1)
                    elseif tag == 406 then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),usePropHandler,getlocal("dialog_title_prompt"),getlocal("activity_miBao_usePropCost",{needGems}),nil,self.layerNum+1)
                    end
                end
            else
                socketHelper:useProc(tag,nil,callbackUseProc1)
            end
        else
            local active = false -- 头像相关使用前是否已经激活
            -- if tonumber(RemoveFirstChar(pid)) > 2129 and tonumber(RemoveFirstChar(pid)) < 2165 and propCfg[pid].useGetPic ~= nil and playerVoApi:checkIfActiveById(propCfg[pid].useGetPic.pid) then
            if propCfg[pid].useGetPic ~= nil and playerVoApi:checkIfActiveById(propCfg[pid].useGetPic.pid) then
                active = true
            end
            -- 使用道具socket回调方法
            local function callbackUseProc(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    tenderVoApi:useGetTender(pid)
                    if tag==14 or tag==45 or tag==46 then
                        G_addSelfProtectHandler(sData)
                    end
                    --统计使用物品
                    if num then
                        statisticsHelper:useItem(pid,num)
                    else
                        statisticsHelper:useItem(pid,1)
                    end
                    if sData.data and sData.data.accReward then
                        local accessory=sData.data.accReward
                        accessoryVoApi:addNewData(accessory)
                    end

                    -- 更新内政官碎片等数据
                    if sData.data and sData.data.minister then
                        heroMinisterVoApi:updateData(sData)
                    end

                    -- 更新将领装备经验数据
                    if sData.data and sData.data.equip and heroEquipVoApi then
                        heroEquipVoApi:formatData(sData.data.equip)
                    end

                    -- 配件类型的道具
                    if sData.data and sData.data.reward then
                        -- FormatItem2(sData.data.reward,nil,true)
                        local rdTb = FormatItem(sData.data.reward,false)
                        local isAccessoryBox = false
                        for k, v in pairs(rdTb) do
                            if v.type == "e" then
                                isAccessoryBox = true
                                G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                            elseif v.type == "lhgf" then
                                G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                            end
                        end
                        if isAccessoryBox == true then
                            eventDispatcher:dispatchEvent("accessory.data.refresh",{type={1, 2}})
                        end
                    end

                    if propCfg[pid].isRandom==1 and sData.data and sData.data.reward then
                        local reward=FormatItem(sData.data.reward,false)
                        local awardList=reward
                        for k,v in pairs(awardList) do
                            if v.type=="se" then--超级装备
                                local equipCfg = superEquipVoApi:getEquipCfgById(v.key)
                                v.equipColor = equipCfg.color
                                if pid ~= "p5162" then --使用常规橙色超装箱时不需要前端手动加，其他道具暂未测试
                                    G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                                end
                                -- G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                            elseif v.type=="tac" and (sData.data.comfresolve == nil or sData.data.comfresolve == 0) then--战术组件
                                G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                            elseif v.type=="warTech" or v.type=="shiparc" then
                                G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                            elseif v.type=="relic" then
                                G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                            end
                        end

                        G_showRewardTip(reward)
                        if tag == 407 then -- 当玩家使用【完整的藏宝图】获得高级道具时，将在世界聊天广播如下内容：
                            local showMessage = false

                            local vo=activityVoApi:getActivityVo("miBao")
                            if vo~=nil or activityVoApi:isStart(vo) == false then
                                self:refreshBag(idx)
                                do
                                    return
                                end
                            end
                            require "luascript/script/game/gamemodel/activity/acMiBaoVoApi"
                            local advanced = acMiBaoVoApi:getAdvanced()
                            local function isAdvanced(pid)
                                for k,v in pairs(advanced) do
                                    if v == pid then
                                        return true
                                    end
                                end
                                return false
                            end
                            for rk,rv in pairs(sData.data.reward) do
                                if rk == "p" then
                                    for rk1,rv1 in pairs(rv) do
                                        if rk1 ~= nil and rv1 > 0 and isAdvanced(rk1) == true then
                                            showMessage = true
                                            break
                                        end
                                    end
                                end 
                            end
                            if showMessage == true then
                                local message={key="activity_miBao_noteMsg",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),G_showRewardTip(reward, false, true)}}
                                chatVoApi:sendSystemMessage(message)
                            end
                        end  
                    elseif (self.selectedSubTabIndex==10 or self.selectedSubTabIndex==14) and propCfg[pid].useGetResource then
                      local reward={}
                      for k,v in pairs(propCfg[pid].useGetResource) do
                        local key=k
                        local totalNum=v
                        if num and num>0 then
                          totalNum=v*num
                        end
                        local name,pic,desc,id,index,eType,equipId,bgname = getItem(key,"u")
                        local award={type="u",key=key,pic=pic,name=name,num=totalNum,desc=desc,id=id,iconbg=bgname}
                         table.insert(reward,award)
                      end
                      require "luascript/script/game/scene/gamedialog/newTipSmallDialog"
                      newTipSmallDialog:showNewTipsDialog(reward,self.layerNum+1)
                    elseif propCfg[pid].composeGetProp and sData.data and sData.data.reward and next(sData.data.reward)~=nil then 
                      local reward=FormatItem(sData.data.reward,false)
                      G_showRewardTip(reward)
                    elseif propCfg[pid].composeGetProp and propCfg[pid].composeGetProp[2] then
                        local reward = {p={}}
                        reward.p[""..string.sub(propCfg[pid].composeGetProp[2][1],7,-1)] = propCfg[pid].composeGetProp[2][2] * num / propCfg[pid].composeGetProp[1]
                        
                        G_showRewardTip(FormatItem(reward))
                    elseif sData.data and sData.data.actreward then
                        local rewardTb=sData.data.actreward.anniversary2
                        if rewardTb then
                            local rdNum=rewardTb["anv_a1"]
                            if rdNum and rdNum>0 then
                                local kaName=getlocal("ac_anniversary2_anv_a1")
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_an2_use_porp_tips",{kaName,rdNum}),30)
                            end
                            local rdNum2=rewardTb["anv_a2"]
                            if rdNum2 and rdNum2>0 then
                                local kaName2=getlocal("ac_anniversary2_anv_a2")
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_an2_use_porp_tips",{kaName2,rdNum2}),30)
                            end
                        end
                    elseif propCfg[pid].useGetTender then
                        local rewardTb = G_rewardFromPropCfg(pid)
                        G_showRewardTip(rewardTb)
                    elseif propCfg[pid] and propCfg[pid].useGetSuccinct then
                        if sData.data.accessory then
                            accessoryVoApi:updateAccData(sData)
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[pid].name)}),28)
                        end
                    elseif propCfg[pid].useGetryml then
                        local acRymlVo = activityVoApi:getActivityVo("ryml")
                        if acRymlVo and activityVoApi:isStart(acRymlVo)==true and playerVoApi:getPlayerLevel()>=acRymlVo.acCfg.levelLimit and G_isShowZeroPay("ryml")==true then
                            local rewardTb = G_rewardFromPropCfg(pid)
                            for k, v in pairs(rewardTb) do
                                if num and num>0 then
                                    v.num = v.num * num
                                end
                            end
                            G_showRewardTip(rewardTb)
                        else
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[pid].name)}),28)
                        end
                    elseif propCfg[pid].useGetNhscProp then -- nhsc补偿道具使用
                        local acNhscVo = dailyActivityVoApi:getActivityVo("nhsc")
                        if acNhscVo ~= nil and activityVoApi:isStart(acNhscVo) then
                            local rewardTb = G_rewardFromPropCfg(pid)
                            for k, v in pairs(rewardTb) do
                                if num and num>0 then
                                    v.num = v.num * num
                                end
                            end
                            G_showRewardTip(rewardTb)
                        else
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[pid].name)}),28)
                        end
                    elseif propCfg[pid].useGetMedal and sData.data and sData.data.reward  then
                        -- local gemNum=propCfg[pid].useGetMedal.backProps.userinfo_gems
                        FormatItem2(sData.data.reward, true, true)
                    elseif propCfg[pid].useGetUniformPool and sData.data.auReward and sData.data.auReward.aum and #sData.data.auReward.aum > 0 then -- 军装的特殊展示效果
                        if self.effectLayer == nil then
                            local function clickBgHandler()
                                if self.rewardLayer then
                                    self.rewardLayer:removeFromParentAndCleanup(true)
                                    self.rewardLayer = nil
                                end
                            end
                            local function effectEndFunc()
                                self.effectLayer:removeFromParentAndCleanup(true)
                                self.effectLayer = nil
                            end
                            self.rewardLayer, self.effectLayer = G_displayArmyUniformEff(sData.data.auReward.aum, self.bgLayer, self.layerNum, clickBgHandler, effectEndFunc)
                        end
                    elseif propCfg[pid].useGetUnlockTender and sData.data then -- 使用补给品解锁图纸
                        local rewardTb = FormatItem(sData.data.reward)
                        if SizeOfTable(rewardTb) > 0 then -- 获得钻石
                            local str = getlocal("use_prop_success",{getlocal(propCfg[pid].name)})
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
                            FormatItem2(sData.data.reward, true, true)
                        else -- 解锁了补给品
                            local tenderPropId = propCfg[pid].useGetUnlockTender.id
                            local tenderCfg = tenderVoApi:getCfg(3)[tenderPropId]
                            -- 前往补给品成产界面的确认弹板
                            local function gotoHandler()
                                tenderVoApi:showPropComposeDialog(self.layerNum, 0, tenderPropId)
                                self:close()
                            end
                            local tipStr = getlocal("tender_unlockSD_lb3", {getlocal(tenderCfg.name)})
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoHandler,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1, nil, nil,nil,getlocal("activity_heartOfIron_goto"))
                        end
                    
                    elseif propCfg[pid] and propCfg[pid].useGetEquipWash then
                        if sData.data.sequip then
                            superEquipVoApi:initData(sData.data.sequip)
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[pid].name)}),28)
                        end
                    elseif propCfg[pid] and propCfg[pid].useGetroletitle and sData.data and sData.data.reward then -- 称号道具
                        FormatItem2(sData.data.reward, true, true)
                    elseif propCfg[pid] and propCfg[pid].useGetProp and sData.data and sData.data.reward then
                        FormatItem2(sData.data.reward, nil, true)
                    else

                        -- 使用元宵城堡放置道具，需要刷新对应坐标的地图
                        if sData and sData.data and sData.data.yxcb and sData.data.yxcb.land and sData.data.yxcb.land.x and sData.data.yxcb.land.y then
                            local mapX, mapY = tonumber(sData.data.yxcb.land.x), tonumber(sData.data.yxcb.land.y)
                            -- 后端地图数据刷新有延迟，前端等待1秒再请求
                            local function waitForCallBack()
                                worldBaseVoApi:addMapObj(mapX, mapY, G_landType_acYxcb)
                                armyGatherVoApi:worldFocusPos(mapX,mapY)
                                if acYxcbVoApi then
                                    acYxcbVoApi:chatToAllServerChangeMap(mapX,mapY)
                                end
                            end
                            G_showLoginLoading(1,true,waitForCallBack)
                            do return end
                        end
                        if propCfg[pid].useGetBoatSkin and sData.data and sData.data.reward then
                            local boatSkinRwd=FormatItem(sData.data.reward,false)
                            for k,v in pairs(boatSkinRwd) do
                                G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                            end
                            G_showRewardTip(boatSkinRwd)
                        elseif propCfg[pid].useGetSoul and sData.data and sData.data.reward then
                            FormatItem2(sData.data.reward, true, true)
                        elseif propCfg[pid].useGetAllianceFund then -- 军团资金道具使用后刷新
                            local allianceFundAddNum = propCfg[pid].useGetAllianceFund.fund 
                            if num ~= nil then
                                allianceFundAddNum = allianceFundAddNum *num
                            end
                             allianceVoApi:changeAlliancePoint(allianceFundAddNum)
                        end
                        local str = ""
                        -- if active and propCfg[pid].useGetPic ~= nil and  propCfg[pid].useGetPic.gem ~= nil then
                        if active == true and  propCfg[pid].useGetPic.gem ~= nil then
                            local pType = string.sub(propCfg[pid].useGetPic.pid,1,1)
                            if pType == "p" then
                              str = getlocal("player_photo_useSuccess",{propCfg[pid].useGetPic.gem})
                            else
                              str = getlocal("player_photo_useSuccess_"..pType,{propCfg[pid].useGetPic.gem})
                            end
                        else
                            str = getlocal("use_prop_success",{getlocal(propCfg[pid].name)})
                        end

                        if propCfg[pid].useGetImage then
                            local getNum=propCfg[pid].useGetImage.gem
                            str = getlocal("player_photo_useSuccess_f", {getNum})
                            playerVoApi:setGems(playerVoApi:getGems()+getNum)
                        end
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
                    end
                    self:refreshBag(idx)

                    if propCfg[pid].useGetPic ~= nil and (sData.data.picstore or sData.data.picstore2) then
                        playerVoApi:resetPicList(sData.data.picstore,sData.data.picstore2)
                    end

                    if propCfg[pid].useGetBaseskin and sData and sData.data then
                      if sData.data.reward then
                          local reward=FormatItem2(sData.data.reward,true,true)
                        --   G_showRewardTip(reward)
                      end
                      if sData.data.baseskin then
                          baseSkinVoApi:initData(sData.data.baseskin)
                      end
                    end

                    if propCfg[pid].useGetBasewall and sData and sData.data then
                        if sData.data.reward then
                            local reward=FormatItem2(sData.data.reward,true,true)
                            -- G_showRewardTip(reward)
                        end
                        if sData.data.basewall then
                            baseWallVoApi:initData(sData.data.basewall)
                        end
                      end
                      
                    if (propCfg[pid].useGetTrade or propCfg[pid].useGetSpy or propCfg[pid].useGetBaseMove) and sData and sData.data then
                        if sData.data.reward then
                            FormatItem2(sData.data.reward,nil,true)
                        end
                    end

                    -- 需要刷新自己在直接的基地外观
                    if refreshSkin~=nil and refreshSkin==true then
                        -- 如果玩家游戏设置里面装扮的开关是关闭的，则需要提示玩家
                        if worldBaseVoApi:getShowSkinFlag()~=true then
                            local function setShowSkinSetting( ... )
                                -- 先复位按钮状态，等数据返回成功之后再设置按钮状态
                                local function gameSettingsCallback(fn,data)
                                    if base:checkServerData(data)==true then
                                        CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_showBaseSkin,2)
                                        CCUserDefault:sharedUserDefault():flush()
                                        worldBaseVoApi:showBaseSkin(true)
                                    end
                                end
                                local sid="s"..5
                                local autoSwitch=1
                                socketHelper:gameSettings(sid,autoSwitch,gameSettingsCallback)
                            end
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),setShowSkinSetting,getlocal("dialog_title_prompt"),getlocal("player_skin_switch_prompt"),nil,self.layerNum+1,nil,nil,nil,getlocal("open_setting"))
                        else
                            -- 刷新世界地图上的建筑
                            worldBaseVoApi:refreshBaseData()
                        end
                    end
                end
            end

            local function useConfirm()
                if num and num>1 then
                    socketHelper:useProc(tag,nil,callbackUseProc,nil,nil,num)
                else
                    socketHelper:useProc(tag,nil,callbackUseProc)
                end
            end

            local getLimitCount = false -- 是否达到物品的容量上限
            local tipStr = ""
            -- useGetTender
            if propCfg[pid].useGetTender and propCfg[pid].tenderWeight then
                tipStr = getlocal("prop_useGetLimit_tip1")
                getLimitCount = (tenderVoApi:checkBagWeight(propCfg[pid].tenderWeight)==false)
            end

            if propCfg[pid].useGetImage then
                local function callFun()
                    local isUnlockTmp = armyUniformVoApi:checkImageUnlock2(propCfg[pid].useGetImage.iid)
                    if isUnlockTmp==false then
                        playerVoApi:showPlayerDialog(1,self.layerNum,nil,true)
                        self:close()
                    else
                        useConfirm()
                    end
                end
                local function requestCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        callFun()
                    end
                end
                if base.armyUniformSwitch==1 then
                    armyUniformVoApi:requestInit(callFun)
                else
                    socketHelper:aum_getimg(requestCallBack)
                end
                return false
            end

            -- useGetArmor
            if propCfg[pid].useGetArmor then
                local reward=G_rewardFromPropCfg(pid)[1]
                if reward.type == "am" and reward.key ~= "exp" then
                    local amInfo=armorMatrixVoApi:getArmorMatrixInfo()
                    local maxCount -- 仓库容量
                    local curCount -- 当前方阵数量
                    if amInfo and amInfo.count then
                        maxCount = amInfo.count
                    end

                    local bagList = armorMatrixVoApi:getBagList()
                    curCount=SizeOfTable(bagList)

                    if maxCount and curCount and curCount >= maxCount then
                        tipStr = getlocal("prop_useGetLimit_tip2")
                        getLimitCount = true
                    end
                end
            end

            -- 方阵宝箱
            if propCfg[pid].useGetPool then
                local rewardTable=G_rewardFromPropCfg(pid)
                if rewardTable[1].type == "am" then -- 方阵
                    local amInfo=armorMatrixVoApi:getArmorMatrixInfo()
                    local maxCount -- 仓库容量
                    local curCount -- 当前方阵数量
                    if amInfo and amInfo.count then
                        maxCount = amInfo.count
                    end

                    local bagList = armorMatrixVoApi:getBagList()
                    curCount=SizeOfTable(bagList)

                    if curCount == maxCount or (num and (curCount + num > maxCount)) then
                        tipStr = getlocal("prop_useGetLimit_tip2")
                        getLimitCount = true
                    end
                end
            end
            
            if propCfg[pid].maxWeight then -- 补给品正常掉落的话需要的最大空间
                local needNum=propCfg[pid].maxWeight
                if num and num > 1 then
                    needNum=needNum*num
                end
                
                tipStr = getlocal("prop_useGetLimit_tip1")
                -- 检查补给品仓库剩余空间够不够
                getLimitCount = (tenderVoApi:checkBagWeight(needNum)==false)
            end 

            -- 达到上限
            if getLimitCount == true and tipStr ~= "" then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
                do return end
            end

            if propCfg[pid].useGetryml then -- 需要判断是不是在活动时间之内（不在活动期使用什么都得不到）
                local isStart = false
                local acRymlVo = activityVoApi:getActivityVo("ryml")
                if acRymlVo and activityVoApi:isStart(acRymlVo)==true and playerVoApi:getPlayerLevel()>=acRymlVo.acCfg.levelLimit and G_isShowZeroPay("ryml")==true then
                    isStart = true
                end

                if isStart == false then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),useConfirm,getlocal("dialog_title_prompt"),getlocal("ac_rymlProp_useTip"),nil,self.layerNum+1)
                else
                    useConfirm()
                end
            elseif propCfg[pid].useGetNhscProp then
                local isOpen = false
                local acNhscVo = dailyActivityVoApi:getActivityVo("nhsc")
                if acNhscVo ~= nil and activityVoApi:isStart(acNhscVo) then
                    isOpen = true
                end

                if isOpen == true then
                    useConfirm()
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_nhscProp_useTip"),30)
                end
            elseif G_checkPropCanUpgrade(propCfg[pid]) then
                G_showPropUpgradeSmallDialog(layerNum,self,pid,callbackUseProc)
            elseif propCfg[pid].uesGetLimit then
                local maxNum=base.ulimit[1]
                local useNum=base.ulimit[2]
                local curNum=propCfg[pid].picNums
                if maxNum and maxNum~=curNum then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),useConfirm,getlocal("dialog_title_prompt"),getlocal("make_ship_tips"),nil,self.layerNum+1,nil,nil,nilFun,getlocal("confirm"),getlocal("cancel"))
                else
                    useConfirm()
                end
            else
                useConfirm()
            end
        end

        if G_getCache("hcgc_task_guid9")=="true" then
            hcgcGuide:toNextStep(9, 4, "hcgc_task_guid9")
        end
        return true
    end

    local function showMutilSelectDialog(useNum)

        -- 补给品仓库剩余空间不足的判断
        if propCfg[pid].maxWeight then -- 补给品正常掉落的话需要的最大空间
            local needNum=propCfg[pid].maxWeight
            if num and num > 1 then
                needNum=needNum*num
            end
            
            local tipString = getlocal("prop_useGetLimit_tip1")
            -- 检查补给品仓库剩余空间够不够
            local getLimit = (tenderVoApi:checkBagWeight(needNum)==false)
            if getLimit == true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipString,30)
                do return end
            end
        end 

        -- 方阵使用时空间不足的判断
        if propCfg[pid].useGetPool then
            local rewardTable=G_rewardFromPropCfg(pid)
            if rewardTable[1].type == "am" then -- 方阵
                local amInfo=armorMatrixVoApi:getArmorMatrixInfo()
                local maxCount -- 仓库容量
                local curCount -- 当前方阵数量
                if amInfo and amInfo.count then
                    maxCount = amInfo.count
                end

                local bagList = armorMatrixVoApi:getBagList()
                curCount=SizeOfTable(bagList)

                local getLimitCount = (curCount == maxCount) or (num and (curCount + num > maxCount))

                if getLimitCount == true then
                    local tipString = getlocal("prop_useGetLimit_tip2")
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipString,30)
                    do return end
                end
            end
        end

        local function useMutiSelectCallBack()
            self:refreshBag(idx)
            tenderVoApi:useGetTender(pid)
        end
        smallDialog:showMutilSelectOnePropDialog(pid,propCfg[pid].mutiSelect,self.layerNum+1,getlocal(propCfg[pid].name),useMutiSelectCallBack,useNum)
    end

    local function canUseProps(tag,object,num)
        --间谍雷达
        if self:useBuffItem(tag,idx)>1 then
           do return end
        end

        if tag==409 then
           self:close()
           smallDialog:showSearchForDialog(self.layerNum+1)

           do
             return
           end
        end

        local function refreshBagChageName()
          self:refreshBag()
        end
        if tag==3308 then--角色改名卡
          -- mainUI:showCreateNewRole(true,self.layerNum + 1,true,refreshBagChageName)
          if GM_UidCfg and GM_UidCfg[playerVoApi:getUid()] == 1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("changenameTip_Gm"),30)
          else
            local limitTime = playerVoApi:getChangeNameCD()
            if limitTime > 0 then
              smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("changenameTip_timeLimit2",{GetTimeForItemStrState(limitTime)}),30)
            else
              require "luascript/script/game/scene/gamedialog/mergerServersChangeNameDialog"
              mergerServersChangeNameDialog:create(self.layerNum+1,getlocal("player_changeName"),getlocal("changenameTip_tip"),1,refreshBagChageName,CCSizeMake(500,500),true)
            end
          end
          do return end
        end

        if tag==4850 then--军团改名卡
          if allianceVoApi:isHasAlliance()==false then
            --没有军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("player_change_team_name"),30)
            do return end
          end
          require "luascript/script/game/scene/gamedialog/mergerServersChangeNameDialog"
          mergerServersChangeNameDialog:create(self.layerNum+1,getlocal("alliance_changeName"),getlocal("player_change_team_name2"),2,refreshBagChageName,CCSizeMake(500,400),true)
          do return end
        end
        
        if tag==1030 or tag==1031 or tag==1032 or tag==1033 then
            if propCfg["p"..tag].rolelevel>playerVoApi:getPlayerLevel() then
                  do
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("needRoleLevel",{propCfg["p"..tag].rolelevel}),nil,self.layerNum+1)
                        do return end
                  end
            end
        end

        if tag==15 or tag==16 or tag==14 or tag==45 or tag==46 then
            if playerVoApi:getPlayerLevel()<3 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("needRoleLevel",{3}),nil,self.layerNum+1) 
                do return end
            end
        end
        if tag==14 or tag==45 or tag==46 then
            -- 海域战争保护罩失效提示
            if playerVoApi:getPlayerLevel()>allianceDomainVoApi:getBaseLevelForAttackFly() and allianceDomainVoApi:checkUserCanAttackFly(playerVoApi:getPlayerLevel(),playerVoApi:getPlayerAname(),playerVoApi:getMapX(),playerVoApi:getMapY())==true then
                local function onConfirm()
                    usePropsCallback(tag,object)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("allianceDomain_war_use_protect_prompt"),nil,self.layerNum+1)
                return false
            end
        end
        if propCfg["p"..tag].rolelevel~=nil then
            if playerVoApi:getPlayerLevel()<propCfg["p"..tag].rolelevel then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("needRoleLevel",{propCfg["p"..tag].rolelevel}),nil,self.layerNum+1) 
                do return end
            end
        end
        -- 配件掉落，判断仓库容量是否足够
        if accessoryVoApi.dataNeedRefresh==false then
            if propCfg[pid].aDropMaxNum then
                local leftABagNum=accessoryVoApi:getABagLeftGrid()
                local needNum=propCfg[pid].aDropMaxNum
                if num then
                    needNum=needNum*num
                end
                if leftABagNum and (leftABagNum-needNum<0) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_bag_full"),28)
                    do return end
                end
            end 
            if propCfg[pid].fDropTypeMaxNum then
                if accessoryVoApi:getFragmentByID(propCfg[pid].Aid)==nil then
                    local leftFBagNum=accessoryVoApi:getFBagLeftGrid()
                    local needNum=propCfg[pid].fDropTypeMaxNum
                    if leftFBagNum and (leftFBagNum-needNum<0) then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_bag_full"),28)
                        do return end
                    end
                end
            end
        end


        -- 使用头像类道具
        if propCfg["p"..tag].useGetPic then
            --判断之前要确保头像池已经初始化
            local dTime = propCfg["p"..tag].useGetPic.durationTime
            if dTime and dTime > 0 then
              local flagValue = playerVoApi:checkIfCanUsePhotoProp(propCfg["p"..tag].useGetPic)
              if flagValue == 1 then
                return true
              elseif flagValue == 2 then
                local function onConfirm()
                  usePropsCallback(tag,object)
                end
                local pType = string.sub(propCfg["p"..tag].useGetPic.pid,1,1)
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("playerPhoto_useProp2",{2,getlocal("playerPhoto_"..pType),getlocal(propCfg["p"..tag].name)}),nil,self.layerNum+1)
                return false
              elseif flagValue == 3 then
                local function onConfirm()
                  usePropsCallback(tag,object)
                end
                local pType = string.sub(propCfg["p"..tag].useGetPic.pid,1,1)
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("playerPhoto_useProp1",{getlocal(propCfg["p"..tag].name),getlocal("playerPhoto_"..pType),GetTimeForItemStr(dTime)}),nil,self.layerNum+1)
                return false
              end
            end
        end
        return true
    end

    local function touch1(tag,object)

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
        if tag==904 then
            require "luascript/script/game/gamemodel/friends/friendMailVoApi"
            friendMailVoApi:showSelectFriendDialog(self.layerNum,tag)
            do return end
        end

        -- 馈赠红包特殊化处理
        if tag==3306 or tag==3309 or tag==3311 then
            if base.redGiftSwitch == 0 then
              require "luascript/script/game/gamemodel/friends/friendMailVoApi"
              friendMailVoApi:showSendRedBagSelectFriendDialog(self.layerNum,tag)
            else
              local function sendSuccess()
                  if self then
                     self:close()
                  end
              end
              bagVoApi:showSelectRedBagDialog(self.layerNum+1,tag,sendSuccess)
            end
            do return end
        end

        if tag==3304 or tag==3305 then
            bagVoApi:showSearchSmallDialog(self.layerNum+1,"p"..tag)
            do return end
        end

        if propCfg[pid].useGetRebate~=nil then
          require "luascript/script/game/scene/gamedialog/activityAndNote/acNyxPropUseSDialog"
          local rewardS=acNyxPropUseSDialog:new()
          rewardS:init(pid,self.layerNum+1)
          do return end
        end

        -- 多合一礼包
        if propCfg[pid].mutiSelect~=nil and type(propCfg[pid].mutiSelect)=="table" then
            showMutilSelectDialog()
            do return end
        end

        local function usePropsHandler(tag,object,refreshSkin,num)
            if canUseProps(tag,object)==true then
                usePropsCallback(tag,object,num,refreshSkin)
            end
        end
        if (propCfg[pid].aDropMaxNum or propCfg[pid].fDropTypeMaxNum) and (base.ifAccessoryOpen==1 and accessoryVoApi.dataNeedRefresh==true) then
            local function accDataCallback()
                usePropsHandler(tag,object)
            end
            accessoryVoApi:refreshData(accDataCallback)

        -- 使用皮肤类道具
        elseif propCfg[pid].useGetBaseskin then
            -- 准备使用的装扮id
            local useSkinId = propCfg[pid].useGetBaseskin.id
            -- 当前正在显示中的装扮id
            local nowSkinId = playerVoApi:getSkinVo()
            if nowSkinId and nowSkinId.id>0 then
                if nowSkinId.et == 0 or (nowSkinId.et > 0 and nowSkinId.et>base.serverTime) then
                    nowSkinId = nowSkinId.id
                else
                    nowSkinId = 0
                end
            else
                nowSkinId = 0
            end
            if useSkinId~=nowSkinId then
                local function useSkinPrompt()
                    usePropsHandler(tag,object,true)
                end
                -- 当前没使用皮肤
                if nowSkinId==0 then
                    useSkinPrompt()
                else
                    local tipStr
                    if base.baseSkinSwitch2 == 1 then
                      tipStr = getlocal("baseSkin_use_prompt",{getlocal(propCfg[pid].name)})
                    else
                      tipStr = getlocal("player_skin_use_prompt",{getlocal(propCfg[pid].name)})
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),useSkinPrompt,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
                end  
            else
                -- 如果当前开关打开，显示基地装扮
                if worldBaseVoApi:getShowSkinFlag()==true then
                    usePropsHandler(tag,object)
                else
                    usePropsHandler(tag,object,true)
                end
                
            end
        elseif propCfg[pid].useGetBasewall then
            -- 准备使用的装扮id
            local useSkinId = propCfg[pid].useGetBasewall.id
            -- 当前正在显示中的装扮id
            local nowSkinId = playerVoApi:getWallVo()
            if nowSkinId and nowSkinId.id>0 then
                if nowSkinId.et == 0 or (nowSkinId.et > 0 and nowSkinId.et>base.serverTime) then
                    nowSkinId = nowSkinId.id
                else
                    nowSkinId = 0
                end
            else
                nowSkinId = 0
            end
            if useSkinId~=nowSkinId then
                local function useSkinPrompt()
                    usePropsHandler(tag,object,true)
                end
                -- 当前没使用皮肤
                if nowSkinId==0 then
                    useSkinPrompt()
                else
                    local tipStr
                    if base.baseWallSwitch == 1 then
                      tipStr = getlocal("baseSkin_use_prompt",{getlocal(propCfg[pid].name)})
                    else
                      tipStr = getlocal("player_skin_use_prompt",{getlocal(propCfg[pid].name)})
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),useSkinPrompt,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
                end  
            else
                -- -- 如果当前开关打开，显示基地装扮
                -- if worldBaseVoApi:getShowSkinFlag()==true then
                --     usePropsHandler(tag,object)
                -- else
                    usePropsHandler(tag,object,true)
                -- end
                
            end
        elseif propCfg[pid].useGetPic then
          if playerVoApi:picListIsInit() == true then
            usePropsHandler(tag,object)
          else
            local function getPicList2()
                usePropsHandler(tag,object)
            end
            playerVoApi:getPlayerPhotoList(getPicList2)
          end
        elseif propCfg[pid].composeGetProp then
          local num=propCfg[pid].composeGetProp[1]
          usePropsHandler(tag,object,nil,num)
        elseif propCfg[pid].useGetUnlockTender then -- 使用补给品解锁图纸
            local tenderPropId = propCfg[pid].useGetUnlockTender.id
            local gemCount = propCfg[pid].useGetUnlockTender.gem
            local tenderCfg = tenderVoApi:getCfg(3)[tenderPropId]
            -- 确认弹板
            local function useTenderPropPrompt()
                usePropsHandler(tag,object,true)
            end
            local tipStr = getlocal("tender_unlockSD_lb2", {getlocal(tenderCfg.name), gemCount})
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),useTenderPropPrompt,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)

        else
            usePropsHandler(tag,object)
        end
    end

    local useType=tonumber(clkInfo.cfg.useType) or 0
    local function useHandler(tag,object)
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
        local function usePropsHandler(tag,object)
            local propId=tabItem[idx+1].id
            if canUseProps(propId,object)==true then
                if useType then
                    local function useNumProps(num)
                        if canUseProps(propId,object,num)==true then
                          -- 多合一礼包 批量使用
                            if propCfg[pid].mutiSelect~=nil and type(propCfg[pid].mutiSelect)=="table" then
                                showMutilSelectDialog(num)
                                do return end
                            else
                                usePropsCallback(propId,object,num)
                            end
                        end
                    end
                    if useType==1 then
                        -- smallDialog:showUsePropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,pid,useNumProps)
                        local maxNum
                        if propCfg[pid].useGetUniformPool then -- 军装箱子的做下数量限制
                            maxNum = 10
                        end
                        smallDialog:showUsePropsDialogWithSlider(self.layerNum+1,pid,useNumProps,maxNum)
                    elseif useType==2 then
                        local num=bagVoApi:getItemNumId(propId)
                        if propCfg[pid].aDropMaxNum then
                            local leftABagNum=accessoryVoApi:getABagLeftGrid()
                            if num>leftABagNum then
                                num=leftABagNum
                            end
                        end
                        useNumProps(num)
                    elseif(useType==4)then
                        local num = tabItem[idx+1].num
                        if(propCfg[pid].composeGetProp~=nil)then
                          num=math.floor(tabItem[idx+1].num/propCfg[pid].composeGetProp[1])*propCfg[pid].composeGetProp[1]
                        end
                        useNumProps(num)
                    end
                end
            end
        end
        if (propCfg[pid].aDropMaxNum or propCfg[pid].fDropTypeMaxNum) and (base.ifAccessoryOpen==1 and accessoryVoApi.dataNeedRefresh==true) then
            local function accDataCallback()
                usePropsHandler(tag,object)
            end
            accessoryVoApi:refreshData(accDataCallback)
        else
            usePropsHandler(tag,object)
        end
    end

    local btnY = 36
    local btnTb={}
    if propCfg[pid].isUseable=="true" then
        if (base.bs ~=1) and (pid=="p446" or pid=="p447" or pid=="p448") then
        --经验书一键使用升级将领不开启的话 将领经验书不能在背包中使用
        elseif propCfg[pid].speedType ~= nil then
          --加速道具不能在背包中使用
        else
            local btnTextSize=G_getLS(20,20)
            local menuItem=GetButtonItem("newBag_btn_yellow.png","newBag_btn_yellow.png","newBag_btn_yellow.png",touch1,tabItem[idx+1].id,getlocal("use"),btnTextSize,3689)
            menuItem:getChildByTag(3689):setPositionY(menuItem:getContentSize().height/2+3)
            menuItem:setEnabled(true);
            local menu3=CCMenu:createWithItem(menuItem);
            menu3:setAnchorPoint(ccp(0.5,0.5))
            menu3:setPosition(G_getW(desSp)*0.5,btnY)
            menu3:setTouchPriority(-(self.layerNum-1)*20-2);
            desSp:addChild(menu3,6)

            if(propCfg[pid].composeGetProp~=nil)then
              if(tabItem[idx+1].num>=propCfg[pid].composeGetProp[1])then
              else
                menuItem:setEnabled(false);
              end
            end

            table.insert(btnTb,{name=getlocal("use"),tag=tabItem[idx+1].id,callback=touch1})

            local id=tonumber(pid) or tonumber(RemoveFirstChar(pid))
            if bagVoApi:getItemNumId(id)>1 and G_checkPropCanUpgrade(propCfg[pid]) == false then
                if useType and useType>0 then
                  if(propCfg[pid].composeGetProp==nil or (propCfg[pid].composeGetProp~=nil and tabItem[idx+1].num>=propCfg[pid].composeGetProp[1]*2))then
                    local btnSize = G_getLS(20,20)
                    table.insert(btnTb,{name=getlocal("prop_use_type"..useType),tag=id+100000,callback=useHandler})                      
                    local menuItem1=GetButtonItem("newBag_btn_blue.png","newBag_btn_blue.png","newBag_btn_blue.png",useHandler,id+100000,getlocal("prop_use_type"..useType),btnSize,3690)
                    menuItem1:getChildByTag(3690):setPositionY(menuItem1:getContentSize().height/2+3)
                    menuItem1:setEnabled(true);
                    local menu4=CCMenu:createWithItem(menuItem1);
                    menu4:setAnchorPoint(ccp(0.5,0.5))
                    menu4:setPosition(G_getW(desSp)*0.7,btnY)
                    menu3:setAnchorPoint(ccp(0.5,0.5))
                    menu3:setPosition(G_getW(desSp)*0.3,btnY)
                    menu4:setTouchPriority(-(self.layerNum-1)*20-2);
                    desSp:addChild(menu4,6)

                    if(propCfg[pid].composeGetProp~=nil)then
                      if(tabItem[idx+1].num>=propCfg[pid].composeGetProp[1])then
                      else
                        menuItem1:setEnabled(false);
                      end
                    end
                  end
                end
            end
        end
    else
        local item = platWarVoApi:getMailProp()
        if item and pid == item.key then -- 平台战 入场券
            local function showTicketHandler( ... )
                platWarVoApi:showTicketSmallDialog(self.layerNum + 1, self)
            end
            G_addBtn(desSp, self.layerNum, ccp(G_getW(desSp)*0.5,btnY), getlocal("alliance_list_check_info"), "newBag_btn_yellow.png", "newBag_btn_yellow.png", showTicketHandler, {anchorCcp=ccp(0.5,0.5), childNum= 6, fsize = G_getLS(18,16), scale = 0.9})
        end
    end
    return
end

function propDialog:useBuffItem(id,idx,isUse,num)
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
    local active = false
    if id > 2129 and id < 2165 and propCfg[pid].useGetPic ~= nil and playerVoApi:checkIfActiveById(propCfg[pid].useGetPic.pid) then
       active = true
    end

     local function sure()
       local function callbackUseProc1(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local nameStr=getlocal(propCfg[pid].name)
                local str = ""

                if active and propCfg[pid].useGetPic ~= nil and propCfg[pid].useGetPic.gem ~= nil then
                     str = getlocal("player_photo_useSuccess",{propCfg[pid].useGetPic.gem})
                else
                     str = getlocal("use_prop_success",{nameStr})
                end

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
                self:refreshBag(idx)
            end

       end
       if num and num>1 then
          socketHelper:useProc(id,nil,callbackUseProc1,1,nil,num)
       else
          socketHelper:useProc(id,nil,callbackUseProc1,1)
       end
     end
     local str=""
     local keyTb={[1]="metal",[2]="oil",[3]="silicon",[4]="uranium",[5]="money",[7]="fleetInfoTitle2",[8]="island",[9]="fleetInfoTitle2",[10]="fleetInfoTitle2",[11]="fleetInfoTitle2",[12]="fleetInfoTitle2",[13]="fleetInfoTitle2"}
     for k,v in pairs(buffTb) do
       local ppid = "p"..k
       if propCfg[ppid].buffType~=nil and propCfg[ppid].buffType<6 and propCfg[pid].buffType==6 then 
          str=str..getlocal(keyTb[propCfg[ppid].buffType])
       elseif propCfg[ppid].buffType~=nil and propCfg[pid].buffType==propCfg[ppid].buffType then
          str=getlocal(keyTb[propCfg[ppid].buffType])
       end
     end

     if isUse==true then
         smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sure,getlocal("dialog_title_prompt"),getlocal("sureUseItem1",{str}),nil,self.layerNum+1)
      end
  elseif isEnabledUse==2 then
     local function sure()
       
     end
     smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("sureUseItem2"),nil,self.layerNum + 1)
  elseif isEnabledUse==3 then
     local str=""
     local keyTb={[1]="metal",[2]="oil",[3]="silicon",[4]="uranium",[5]="money",[9]="sample_prop_name_13"}
     for k,v in pairs(buffTb) do
       local ppid = "p"..k
       if propCfg[ppid].buffType~=nil and propCfg[ppid].buffType<6 then 
          str=str..getlocal(keyTb[propCfg[ppid].buffType])
       end
     end
     local function sure()
       
     end
     smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("sureUseItem3",{str}),nil,self.layerNum + 1)

  end
  return isEnabledUse


end

--点击tab页签 idx:索引
function propDialog:tabClick(idx,isEffect)
    
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
     self:removeGuied()
    self:doUserHandler()
    self.tv:reloadData()

    self:updateSubTabs()
end

--点击subTab页签 idx:索引
function propDialog:tabSubClick(idx)
        self.selectIdx = nil
        for k,v in pairs(self.allSubTabs) do
             if v:getTag()==idx then
             
                if self.selectedSubTabIndex==10 then
                    local localNum = bagVoApi:getLocalPropNum()
                    local haveNum = SizeOfTable(self.shoptabItemBag)
                    if localNum~=haveNum then
                        self:updateLocalPropNum(10,haveNum)
                    end
                end

                v:setEnabled(false)
                self.selectedSubTabIndex=idx
                self.preSelectedSubTabIndex = idx

                local num = 0
                if idx==10 then
                    num = SizeOfTable(self.shoptabItemBag)
                elseif idx==11 then
                    num = SizeOfTable(self.shoptabItemBagType1)
                elseif idx==12 then
                    num = SizeOfTable(self.shoptabItemBagType2)
                elseif idx==13 then
                    num = SizeOfTable(self.shoptabItemBagType3)
                elseif idx==14 then
                    num = SizeOfTable(self.shoptabItemBagType4)
                end
                -- 点击页签，更新本地物品数量
                self:updateLocalPropNum(idx,num)
                self:updateSubTabs()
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

        if idx==12 and G_getCache("hcgc_task_guid9")=="true" then
            hcgcGuide:toNextStep(9, 3, "hcgc_task_guid9")
        end
end

--用户处理特殊需求,没有可以不写此方法
function propDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function propDialog:cellClick(idx)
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

function propDialog:getSearchItemTb()

end

function propDialog:refreshBag(idx)
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end

    bagVoApi:setNewItem()
    if self==nil or self.bgLayer==nil then
        do return end
    end
    
    self:refreshShopBagItems()

    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end

    -- local recordPoint = self.tv:getRecordPoint()
    
    local itemTb = {}
    local num = 0
    if self.selectedSubTabIndex==10 then
        itemTb = self.shoptabItemBag
        num = SizeOfTable(self.shoptabItemBag)
    elseif self.selectedSubTabIndex==11 then
        itemTb = self.shoptabItemBagType1
        num = SizeOfTable(self.shoptabItemBagType1)
    elseif self.selectedSubTabIndex==12 then
        itemTb = self.shoptabItemBagType2
        num = SizeOfTable(self.shoptabItemBagType2)
    elseif self.selectedSubTabIndex==13 then
        itemTb = self.shoptabItemBagType3
        num = SizeOfTable(self.shoptabItemBagType3)
    elseif self.selectedSubTabIndex==14 then
        self.shoptabItemBagType4=bagVoApi:matchingSearch(self.searchStr)
        itemTb = self.shoptabItemBagType4
        num = SizeOfTable(self.shoptabItemBagType4)
        self.shopTabItemNum[5] = num
        self.selectIdx = nil
        self.clkInfo=nil
    end

    -- 点击页签，更新本地物品数量
    self:updateLocalPropNum(self.selectedSubTabIndex,num)

    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end

    local isRe = false
    if (self.clkInfo and itemTb[self.clkInfo.idx+1]==nil) or (self.clkInfo and itemTb[self.clkInfo.idx+1] and itemTb[self.clkInfo.idx+1].id~=self.clkInfo.oneItem.id) then
        if num~=SizeOfTable(self.clkInfo.tabItem) then
            if self.clkInfo.idx<4*5 then
                isRe = true
            end
        end
        self.selectIdx = nil
        self.clkInfo = nil
    end

    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()

    self:updateSubTabs()

    if idx and idx>3 and isRe==false then
        if self.selectedSubTabIndex==10 then
            if SizeOfTable(self.shoptabItemBag)>4 then
                self.tv:recoverToRecordPoint(recordPoint)
            end
        elseif self.selectedSubTabIndex==11 then
            if SizeOfTable(self.shoptabItemBagType1)>4 then
                self.tv:recoverToRecordPoint(recordPoint)
            end
        elseif self.selectedSubTabIndex==12 then
            if SizeOfTable(self.shoptabItemBagType2)>4 then
                self.tv:recoverToRecordPoint(recordPoint)
            end
        elseif self.selectedSubTabIndex==13 then
            if SizeOfTable(self.shoptabItemBagType3)>4 then
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end


end

function propDialog:createSearchPage()
    self.searchBtn:setVisible(false)
    self.selectIdx = nil
    for k,v in pairs(self.allSubTabs) do
        v:setVisible(false)
    end

    local layerNum = self.layerNum + 1
    --搜索框 
    local inputBg = G_addScale9Sp(self.bgLayer, ccp(5, G_SH-82), "newBag_search.png",
                    CCRect(22, 22, 1, 1), CCSizeMake(G_SW-10, 65), { anchorCcp=ccp(0, 1)} )
    self.searchBg = inputBg

    --屏蔽下层触摸 opacity = 180,
    G_addScale9Sp(inputBg, ccp( G_getW(inputBg) * 0.5, G_getH(inputBg) * 0.5), "newBag_search.png",
                            CCRect(1, 1, 1, 1), CCSizeMake(G_getW(inputBg) + 20, G_getH(inputBg) + 10), 
                            { opacity = 0, anchorCcp=ccp(0.5, 0.5), touchNum =1, layerNum = layerNum, function () end   } )
    --放大镜 
    local glassSp = G_addSp(inputBg, ccp(10, G_getH(inputBg) * 0.5),"newBag_fdj.png", 
                        {anchorCcp = ccp(0, 0.5), layerNum = layerNum , callFun = handler(self, self.onClickSearch)  })
    --一根线
    local lineSp = G_addSp(inputBg, ccp( G_getPx(glassSp) + G_getW(glassSp) + 10, G_getH(inputBg) * 0.5),"newBag_line.png", {anchorCcp = ccp(0, 0.5) })

    --取消按钮
    local btn = G_createBotton(inputBg,ccp( G_getW(inputBg) - 50, G_getH(inputBg) * 0.5),{getlocal("cancel"), G_getLS(22, 18)},"newBag_cancel.png","newBag_cancel.png","newBag_cancel.png",
                    handler(self, self.onClickCancelSearch), 1, -(layerNum - 1) * 20 - 5, 10, nil, ccp(1, 0.5))
  
    --输入提示
    local searchLbX = G_getPx(lineSp) + G_getW(lineSp) + 10
    local searchWidth = G_getW(inputBg) - searchLbX - G_getW(btn)
    
    local nameBoxBg = LuaCCScale9Sprite:createWithSpriteFrameName("mail_input_bg.png", CCRect(10, 10, 5, 5), function() end)
    nameBoxBg:setContentSize(CCSize(searchWidth, G_getH(inputBg) ))
    nameBoxBg:setPosition(ccp( G_getW(inputBg) * 0.5 - 10, G_getH(inputBg) * 0.5 ))
    nameBoxBg:setOpacity(0)
    inputBg:addChild(nameBoxBg)
    local nameLb = GetTTFLabel(" ", 30)
    nameLb:setAnchorPoint(ccp(0, 0.5))
    nameLb:setPosition(ccp(10, nameBoxBg:getContentSize().height / 2))
    local nameEditBox = customEditBox:new()
    nameEditBox:init(nameBoxBg, nameLb, "inputNameBg.png", nil, -(layerNum - 1) * 20 - 2, 20, handler(self, self.onEditBoxChange), nil, nil,nil, handler(self, self.onEditBoxClick) ,nil,nil,nil, handler(self, self.onEditBoxEnd))
    
    --输入的提示
    self.searchInputTip = G_addWrapLb(inputBg, ccp( G_getW(inputBg) * 0.5, G_getH(inputBg) * 0.5), 
                                getlocal("newBundle_searchTip"), G_getLS(30, 25) , G_getW(inputBg) -  G_getPx(lineSp) * 2 - 30, 
                                { lbType = "left", anchorCcp = ccp(0.5, 0.5), fColor = ccc3(118,125,135) }) 

    -- --没搜索到的提示
    -- self.searchNoTip = G_addWrapLb(inputBg, ccp(315, -G_SH*0.5), 
    --                             getlocal("newBundle_searchNoFind"),  G_getLS(30, 25) , G_getW(inputBg) -  G_getPx(lineSp) * 2 - 30,
    --                             { lbType = "center", anchorCcp = ccp(0.5, 0.5), fColor = ccc3(118,125,135) }) 
    -- self.searchNoTip:setVisible(false)

    self.shoptabItemBagType4={}
    self.tv:reloadData()
end

--点击输入框
function propDialog:onEditBoxClick()
    if self.searchInputTip then 
        self.searchInputTip:setVisible(false)
    end
end
--输入框改变
function propDialog:onEditBoxChange(fn, eB, str, type)
    self.searchStr = str --记录搜索内容
end
--输入框结束 输入完成后自动确认开始搜索
function propDialog:onEditBoxEnd()
    if self.searchStr then 
        self.searchStr = string.gsub(self.searchStr, "\r\n", "") --去除回车换行
        self.searchStr = string.gsub(self.searchStr, "%s+", "") --去除空格   
    end
    if self.searchStr == "" or not self.searchStr then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("newBundle_searchNoInput"), 30)
        return
    end

    self.shoptabItemBagType4=bagVoApi:matchingSearch(self.searchStr)
    self.shopTabItemNum[5] = SizeOfTable(self.shoptabItemBagType4)
    if self.shoptabItemBagType4 and #self.shoptabItemBagType4>0 then  --有结果 隐藏提示
        if self.searchNoTip then 
            self.searchNoTip:setVisible(false)
        end
    else --没有结果 显示提示
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("newBundle_searchNoFind"), 30)
        return   
    end

    self.tv:reloadData()

    if self.searchInputTip then 
        self.searchInputTip:setVisible(false)
    end    
end

--点击搜索按钮
function propDialog:onClickSearch()
    --输入结束自动搜索 暂时用不上
end

--点击取消
function propDialog:onClickCancelSearch()
    self.searchStr = ""
    if self.searchBg then
        self.searchBg:removeFromParentAndCleanup(true)
        self.searchBg = nil
    end

    local idx = self.preSelectedSubTabIndex or 10
    self:tabSubClick(idx)

    self.searchBtn:setVisible(true)
    for k,v in pairs(self.allSubTabs) do
        v:setVisible(true)
    end
end

--新的判断tab上是否显示new标识的方法 self.allSubTabs 页面内没有新道具，浏览完全部新道具以及切换到其他页签时要隐藏标示
function propDialog:removeTabNewMark()
    for k, v in pairs(self.tabNewMark) do
        if k ~= (self.selectedSubTabIndex-9) and self.tabViewed[k] and self.tabViewed[k] == true then
            v:setVisible(false)
        end
        
        if #self.newMarkPosTb[k] < 1 then
            v:setVisible(false)
        end
    end
end

--self.selectedSubTabIndex编号10～13，4个页签内是否有新道具 将新道具写入self.newMarkPosTb
function propDialog:tabHaveNewItem()
    if self.tab1NeedRefresh == nil then
        for k, v in pairs(self.shoptabItemBag) do
            self.tab1NeedRefresh = false
            local pId = "p"..v.id
            if bagVoApi:getItemNewMark(pId) == true then
                local tempTb = {idx = k,pId = pId}
                table.insert(self.newMarkPosTb[1],tempTb)
            end
        end
    end

    if self.tab2NeedRefresh == nil then
        for k, v in pairs(self.shoptabItemBagType1) do
            self.tab2NeedRefresh = false
            local pId = "p"..v.id
            local pId = "p"..v.id
            if bagVoApi:getItemNewMark(pId) == true then
                local tempTb = {idx = k,pId = pId}
                table.insert(self.newMarkPosTb[2],tempTb)
            end
        end
    end

    if self.tab3NeedRefresh == nil then
        for k, v in pairs(self.shoptabItemBagType2) do
            self.tab3NeedRefresh = false
            local pId = "p"..v.id
            if bagVoApi:getItemNewMark(pId) == true then
                local tempTb = {idx = k,pId = pId}
                table.insert(self.newMarkPosTb[3],tempTb)
            end
        end
    end

    if self.tab4NeedRefresh == nil then
        for k, v in pairs(self.shoptabItemBagType3) do
            self.tab4NeedRefresh = false
            local pId = "p"..v.id
            if bagVoApi:getItemNewMark(pId) == true then
                local tempTb = {idx = k,pId = pId}
                table.insert(self.newMarkPosTb[4],tempTb)
            end
        end
    end
    
    self:removeTabNewMark()
end

--根据self.tv的位置 判断道具是否出现在屏幕内 并移除出现在屏幕内的道具的初见标记 **只G_setCache
function propDialog:removeItemNewMark(removeIdx)
    local curItemTb
    local curTab
    if self.selectedSubTabIndex == 10 then
        curItemTb = bagVoApi:getShopItemByType(2)
        curTab = 1
    elseif self.selectedSubTabIndex == 11 then
        curItemTb = bagVoApi:getShopItemByType(1)
        curTab = 2
    elseif self.selectedSubTabIndex == 12 then
        curItemTb = bagVoApi:getShopItemByType(3)
        curTab = 3
    elseif self.selectedSubTabIndex == 13 then
        curItemTb = bagVoApi:getShopItemByType(4)
        curTab = 4
    end
    if curTab then
        for k, v in pairs(self.newMarkPosTb[curTab]) do
            -- if v.idx <= #curItemTb - removeIdx + 1 then
                bagVoApi:clearItemNewMark(v.pId)
                table.remove(self.newMarkPosTb[curTab],k)
            -- end
        end
    end

end

function propDialog:refreshShopBagItems()
    self.shoptabItemBag=bagVoApi:getShopItemByType(2)
    self.shoptabItemBagType1=bagVoApi:getShopItemByType(1)
    self.shoptabItemBagType2=bagVoApi:getShopItemByType(3)
    self.shoptabItemBagType3=bagVoApi:getShopItemByType(4)

    self.shopTabItemNum[1] = SizeOfTable(self.shoptabItemBag)
    self.shopTabItemNum[2] = SizeOfTable(self.shoptabItemBagType1)
    self.shopTabItemNum[3] = SizeOfTable(self.shoptabItemBagType2)
    self.shopTabItemNum[4] = SizeOfTable(self.shoptabItemBagType3)
end

function propDialog:tick()
    self:removeItemNewMark(removeIdx)
    self:removeTabNewMark() 
end

function propDialog:removeGuied()

        G_removeFlicker(self.bgLayer)
    self.isGuide=2;
end

function propDialog:dispose()
    bagVoApi:setNewItem()
    bagVoApi:clearAllNewMark()

    self.newMarkPosTb={{},{},{},{}}
    self.tabViewed={}
    self.tabNewMark={}
    self.tab1NeedRefresh = nil
    self.tab2NeedRefresh = nil
    self.tab3NeedRefresh = nil
    self.tab4NeedRefresh = nil

    if self and self.dialogListener then
        eventDispatcher:removeEventListener("prop.dialog.useProp",self.dialogListener)
    end
    base:removeFromNeedRefresh(self)

    self.__index=nil
    self.leftBtn=nil
    for k,v in pairs(self.expandIdx) do
        v=nil
    end
    self.expandIdx=nil
    
    for k,v in pairs(self.shoptabItemBag) do
        v=nil
    end
    self.shoptabItemBag=nil
    
    for k,v in pairs(self.shoptabItemBagType1) do
        v=nil
    end
    self.shoptabItemBagType1=nil
    
    for k,v in pairs(self.shoptabItemBagType2) do
        v=nil
    end
    self.shoptabItemBagType2=nil
    
    for k,v in pairs(self.shoptabItemBagType3) do
        v=nil
    end
    self.shoptabItemBagType3=nil
    
    self.cellHight=nil

    self.effectLayer = nil

    self=nil


    if G_isPressedPkg()==false then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKeyForce("public/accessoryImage.pvr.ccz")
    else
    end

    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ar/hero_icon_ar.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("ar/hero_icon_ar.png")
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons2.plist")

    --[[
    local acVo = activityVoApi:getActivityVo("miBao")
    if acVo == nil or activityVoApi:isStart(acVo) ~= true then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/mibaoImage.plist")
       acVo = nil
    end
    --]]

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/rechargeNewUI.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newUI_image/newUI_shop_design_image/newUI_shop_design_0.jpg")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/reportandchatimage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/reportandchatimage.pvr.ccz")

    if G_getCache("hcgc_task_guid9")=="true" then
        hcgcGuide:toNextStep(9, 5, "hcgc_task_guid9")
    end

    G_rp("public/acFhjtb/acFhjtbImages")
    G_rp("public/dockRefit/dockRefitImage2")
    G_rp("public/newBag")
end

-- 更新本地物品数量
function propDialog:updateLocalPropNum(type,num)
    -- 子页签index: 10~13 
    bagVoApi:setLocalPropNum(type%10+1,num)
end
