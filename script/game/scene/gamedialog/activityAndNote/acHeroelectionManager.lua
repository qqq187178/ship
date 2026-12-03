acHeroelectionManager=commonDialog:new()

function acHeroelectionManager:new(layerNum,callFun,acVoApi,key)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.layerNum=layerNum
    self.callFun=callFun
    self.isSelect=false
    self.acVoApi=acVoApi
    self.key=key
    return nc
end

--设置对话框里的tableView
function acHeroelectionManager:initTableView()
    if self.panelLineBg then
      self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
      self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-35))
    end
    self.heroTb1=heroVoApi:getHeroList()
    self.tvNum=SizeOfTable(self.heroTb1)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-25-230),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(30,160))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    if SizeOfTable(self.heroTb1)==0 then
       local noHeroLb=GetTTFLabel(getlocal("noHero"),35)
        noHeroLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2))
        self.bgLayer:addChild(noHeroLb)
        noHeroLb:setColor(G_ColorGray)
    end
    
    local function clkHandler()
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)
      if self.callFun then
        self.callFun(self.isSelect,self.heroId)
      end
      self:close()
    end

    local selectBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",clkHandler,nil,getlocal("dailyAnswer_tab1_btn"),25,11)
    selectBtn:setAnchorPoint(ccp(0.5,0))
    local selectMenu=CCMenu:createWithItem(selectBtn)
    selectMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    selectMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,35))
    self.bgLayer:addChild(selectMenu)

    local tipLb = GetTTFLabel(getlocal("ac_heroelection_tab2_tips2"),25)
    tipLb:setAnchorPoint(ccp(0.5,0))
    tipLb:setPosition(ccp(G_VisibleSizeWidth*0.5, 125))
    self.bgLayer:addChild(tipLb)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acHeroelectionManager:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return self.tvNum
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize
       tmpSize=CCSizeMake(400,152)
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
       local rect = CCRect(0, 0, 50, 50);
       local capInSet = CCRect(285, 100, 10, 5)
       local function cellClick(hd,fn,idx)
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          else
            do return end
          end

          self.isSelect=false
          self.heroId=self.heroTb1[idx-1000+1].hid
          if  heroVoApi:isInQueueByHid(self.heroId) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_heroelection_tab2_tip5"),30)
            do return end
         end

          local function realSwitchSubTab(fn,data)
              local ret,sData=base:checkServerData(data)
              if ret==true and sData.data then
                  if sData.data.heroelection then
                      self.acVoApi:updata(sData.data.heroelection)
                  end
                  if sData.data.preview then
                      self.acVoApi:updata(sData.data.preview)
                  end
                  self.selectIdx=idx-1000
                  self:refresh()
                  self.isSelect=true
                  if heroVoApi:isHomeHero(self.heroId) then
                      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_heroelection_tab2_tip6"),30)
                   end
              end
          end
          if self.key=="heroelection" then
              socketHelper:heroelection_rebirth(self.heroId,1,1,realSwitchSubTab)
          elseif(self.key=="bzdh")then
              socketHelper:bzdh_rebirth(self.heroId,1,1,realSwitchSubTab)
          else
              socketHelper:hero_rebirt(self.heroId,1,1,realSwitchSubTab,self.key)
          end
       end

           local bkgName="newLetterBgNoRead.png"
           if self.selectIdx and self.selectIdx==idx then
              bkgName="heroelection_newLetterBgNoRead2.png"
           end

           local hei =150
           local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName(bkgName,capInSet,cellClick)
           backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, hei))
           backSprie:ignoreAnchorPointForPosition(false);
           backSprie:setAnchorPoint(ccp(0,0));
           backSprie:setTag(1000+idx)
           backSprie:setIsSallow(false)
           backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
           cell:addChild(backSprie,1)

           local mIcon=heroVoApi:getHeroIcon(self.heroTb1[idx+1].hid,self.heroTb1[idx+1].productOrder)
           mIcon:setAnchorPoint(ccp(0,0.5))
           mIcon:setPosition(ccp(28,backSprie:getContentSize().height/2))
           backSprie:addChild(mIcon)
           mIcon:setScale(0.6)
           local heroVo=self.heroTb1[idx+1]
           local nameStr=getlocal(heroListCfg[heroVo.hid].heroName)
           if  heroVoApi:isInQueueByHid(heroVo.hid) then
              nameStr=nameStr..getlocal("designate")
           elseif heroVoApi:isHomeHero(heroVo.hid) then
              nameStr=nameStr..getlocal("ac_heroelection_tab2_tip9")
           end

           local nameSize=28
            if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="fr" or  G_getCurChoseLanguage()=="nl" then
                nameSize=20
            end
           local nameLb=GetTTFLabel(nameStr,nameSize)
           local color=heroVoApi:getHeroColor(heroVo.productOrder)
           nameLb:setColor(color)
           nameLb:setAnchorPoint(ccp(0,0.5))
           nameLb:setPosition(ccp(mIcon:getContentSize().width,backSprie:getContentSize().height-50))
           backSprie:addChild(nameLb)
           local lvStr=G_LV()..self.heroTb1[idx+1].level.."/"..G_LV()..heroCfg.heroLevel[self.heroTb1[idx+1].productOrder]
           local lvLb=GetTTFLabel(lvStr,22)
           lvLb:setAnchorPoint(ccp(0,0.5))
           lvLb:setPosition(ccp(mIcon:getContentSize().width,30))
           backSprie:addChild(lvLb)

            local function callBack()
                if self.tv:getIsScrolled()==true then
                    do return end
                end
                local function callBack()
                    self:refresh()
                end
                heroVoApi:showHeroDetailsDialog(self.layerNum, callBack, self.heroTb1[idx+1])
            end
            local selectAllItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",callBack,nil,getlocal("playerInfo"),25)
            selectAllItem:setAnchorPoint(ccp(1,0.5))
            local selectAllBtn=CCMenu:createWithItem(selectAllItem);
            selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-3);
            selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2-30))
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

function acHeroelectionManager:refresh()
  self.heroTb1=heroVoApi:getHeroList()
  self.tvNum=SizeOfTable(self.heroTb1)

  if self.tv then
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()     
    self.tv:recoverToRecordPoint(recordPoint)
  end
end

function acHeroelectionManager:dispose()
    self=nil

end




