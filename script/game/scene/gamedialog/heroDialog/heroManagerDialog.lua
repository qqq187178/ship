heroManagerDialog=commonDialog:new()

function heroManagerDialog:new(layerNum)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.layerNum=layerNum
    self.selTabIdx=1
    return nc
end


function heroManagerDialog:dispose()
    self.expandIdx=nil
    self=nil
    G_rj("public/hero/heroMainBkg.jpg")
end

function heroManagerDialog:resetTab()
    local index = 0
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 70)
        elseif index == 1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 70)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end 
        index = index + 1
    end
    self.selectedTabIndex = 0
end

function heroManagerDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:refresh(true)
end


--设置对话框里的tableView
function heroManagerDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.tvH=G_SH-145
    G_addSp_noPlist(self.bgLayer, "public/hero/heroMainBkg.jpg", ccp(0, G_SH-75), {anchorCcp=ccp(0, 1), childNum=0})

    self:tabClick(0)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,self.tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv, 5)


end

function heroManagerDialog:initTable1(isReset)
    self.heroTb1={}
    self.heroTb2={}

    if self.selTabIdx==1 then
        self.heroTb1=heroVoApi:getHeroList()
        self.heroTb2=heroVoApi:getShowSoul()
    elseif self.selTabIdx==2 then
        self.heroTb1=heroVoApi:getCanHonorHeroList()
    elseif self.selTabIdx==3 then
        local heroList=heroVoApi:getHonoredHeroList()
        for k,v in pairs(heroList) do
            local honor1,honor2 = heroVoApi:checkHonored(v)
            if honor1==true and honor2==nil then
                table.insert(self.heroTb1,v)
            end
        end
    elseif self.selTabIdx==4 then
        local heroList=heroVoApi:getHonoredHeroList()
        for k,v in pairs(heroList) do
            local honor1,honor2 = heroVoApi:checkHonored(v)
            if honor2==true then
                table.insert(self.heroTb1,v)
            end
        end
    end

    self.tvNum=SizeOfTable(self.heroTb1)+SizeOfTable(self.heroTb2)
    self.tvN=SizeOfTable(self.heroTb1)

    if self.noHeroLb==nil then
        self.noHeroLb=G_addLb(self.bgLayer, G_getC(self.bgLayer), getlocal("noHero"), 30, {anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed})
    end
    self.noHeroLb:setVisible(self.tvNum<1)

    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end

    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        if isReset~=true then 
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end  


end

function heroManagerDialog:initTable2()
    self.heroTb1 = heroVoApi:getHeroListByQuality(nil)
    self.heroTb2 = {}

    self.tvNum=SizeOfTable(self.heroTb1)
    self.tvN=SizeOfTable(self.heroTb1)

    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end

    if self.tv then
        self.tv:reloadData()
    end
    if self.noHeroLb then
        self.noHeroLb:setVisible(false)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroManagerDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return math.max(1, math.ceil(self.tvNum/4))
   elseif fn=="tableCellSizeForIndex" then
        if self.selectedTabIndex==0 and idx==0 then
            return  CCSizeMake(150,260)
        end
       return  CCSizeMake(150,200)
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()

       local function tabFun(a,b,tag)
            self.selTabIdx=tag
            self:refresh(true)
       end

       local function initTab()
           for i=1,4 do
               local pic1,pic2=G_getTabPicName(3)
               local sx=20+150*(i-1)
               local sy=210
               if self.selTabIdx~=i then
                   local sp1=G_addSp(cell, ccp(sx, sy), pic1, {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=tabFun, tag=i})
                   G_addLb(sp1, G_getC(sp1), getlocal("newUI_hero_manager_smallTab"..i), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})
                else
                    local sp2=G_addSp(cell, ccp(sx, sy), pic2, {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=tabFun, tag=i})
                    G_addLb(sp2, G_getC(sp2), getlocal("newUI_hero_manager_smallTab"..i), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})
                end
           end
       end

       if self.selectedTabIndex==0 and idx==0 then
            initTab()
        end
 
       local function callBack()
            self:refresh()
        end

       local function showHeroInfo(a,b,tag)
          print(a,b,tag)
          if self.tv:getIsScrolled()==true then
             do return end
          end
          if self.selectedTabIndex==0 then
                heroVoApi:showHeroDetailsDialog(self.layerNum + 1, callBack, self.heroTb1[tag])
            else
                local heroVo = heroVoApi:getHeroVoForBest(self.heroTb1[tag])
                heroVoApi:showHeroDetailsDialog(self.layerNum + 1, nil, heroVo, true)
            end
       end

       for i=1,4 do
          local ixs=idx*4+i
          if ixs<=self.tvN then
              local heroBkg
                if self.selectedTabIndex==0 then
                    local hid=self.heroTb1[ixs].hid
                    local productOrder=self.heroTb1[ixs].productOrder
                    heroBkg=heroVoApi:getHeroIcon2(hid,productOrder,cell, nil, nil, nil, self.heroTb1[ixs])
                else
                    local heroVo = heroVoApi:getHeroVoForBest(self.heroTb1[ixs])
                    heroBkg=heroVoApi:getHeroIcon2(heroVo.hid, heroVo.productOrder, cell, nil, heroVo)
                end
              heroBkg:setScale(0.915)
              heroBkg:setAnchorPoint(ccp(0,1))
              heroBkg:setPosition(12+154*(i-1), 200)

              G_addSp(heroBkg, ccp(0,0), "troops_heroBkg1.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=3, callFun=showHeroInfo, tag=ixs, opacity=0})

              local cvo=heroVoApi:getCurrentHonorHero()
              if cvo and cvo.hid==self.heroTb1[ixs].hid then
                  G_addOneEff(heroBkg, G_getC(heroBkg), 10, "hero_honor_eff_a", {delay = 0.1, childNum=9,blendInfo={GL_SRC_ALPHA,GL_ONE}})
              end
          elseif ixs>self.tvN and ixs<=self.tvNum then
              local sid = self.heroTb2[ixs-self.tvN].sid
              local hid =heroCfg.soul2hero[sid]
              local productOrder=0

              local heroBkg=heroVoApi:getHeroIcon2(hid,productOrder,cell)
              heroBkg:setScale(0.915)
              heroBkg:setAnchorPoint(ccp(0,1))
              heroBkg:setPosition(8+158*(i-1), 200)

              local num = self.heroTb2[ixs-self.tvN].num
              local maxNum=heroListCfg[heroCfg.soul2hero[sid]].fusion.soul[sid]

              G_addSp(heroBkg, ccp(0,0), "troops_heroBkg1.png", {anchorCcp=ccp(0,0), opacity=200, childNum=1})
              G_addWrapLb(heroBkg, ccp(G_getW(heroBkg)*0.5, 120), getlocal("heroMiniSter_lb44"), 22, G_getW(heroBkg)-2, {anchorCcp=ccp(0.5,0.5), boldFlag=true, fColor=G_ColorRed, lbType="center"})

              if num>=maxNum then
                  local function callBack()
                      local function callbackFusion(fn,data)
                          local ret,sData=base:checkServerData(data)
                          if ret==true then
                              local hid=heroCfg.soul2hero[sid]
                              local hData={h={}}
                              hData.h[hid]=heroListCfg[hid].fusion.p
                              local heroTb=FormatItem(hData)
                              if heroTb and heroTb[1] then
                                  G_recruitShowHero(1,heroTb[1],self.layerNum+1)
                              end
                              self:refresh()
                              heroVoApi:getNewHeroChat(hid)
                          end
                      end
                      socketHelper:heroFusion(hid,callbackFusion)
                  end
                  local selectAllItem=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",callBack,nil,getlocal("recruit"),22)
                  selectAllItem:setAnchorPoint(ccp(0.5,0.5))
                  selectAllItem:setScale(0.6)
                  local selectAllBtn=CCMenu:createWithItem(selectAllItem);
                  selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-4);
                  selectAllBtn:setPosition(ccp(G_getW(heroBkg)*0.5, 50))
                  heroBkg:addChild(selectAllBtn,5)
              else
                  G_addLb(heroBkg, ccp(G_getW(heroBkg)*0.5, 50), num.."/"..maxNum, 25, {anchorCcp=ccp(0.5,0.5)})
              end
          end

       end
        

        -- 已经指派
        -- if  heroVoApi:isInQueueByHid(heroVo.hid) then
        --     nameStr=nameStr..getlocal("designate")
        -- end
       
       return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function heroManagerDialog:refresh(isReset)
    if self.selectedTabIndex==0 then
        self:initTable1(isReset)
    else
        self:initTable2()
    end
end






