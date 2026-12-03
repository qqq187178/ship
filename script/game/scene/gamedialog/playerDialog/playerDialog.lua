playerDialog=commonDialog:new()

function playerDialog:new(tabType,layerNum,isGuide,isShowPhoto)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.tableCell1={}
    self.tableCell2={}
    self.tableCellItem2={}
    self.enTime=0
    self.tv2=nil
    
    self.tabType=tabType;
    self.isGuide=isGuide;
    self.isShowPhoto=isShowPhoto
    
    self.dataSource={}
    self.tableCell3={}
    self.tableCellItem3={}
    self.recordPoint1=nil
    self.recordPoint2=nil
    self.recordPoint3=nil
    self.layerNum=layerNum
    
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    self.layerTab4=nil
    
    self.playerTab1=nil
    self.playerTab2=nil
    self.playerTab3=nil
    self.playerTab4=nil
    require "luascript/script/game/scene/gamedialog/playerDialog/playerDialogTab1"
    require "luascript/script/game/scene/gamedialog/playerDialog/playerDialogTab1New"
    require "luascript/script/game/scene/gamedialog/playerDialog/playerDialogTab2"
    require "luascript/script/game/scene/gamedialog/playerDialog/playerDialogTab3"
    require "luascript/script/game/scene/gamedialog/armyUniform/playerArmyUniformDialogTab"
    return nc
end

--设置或修改每个Tab页签
function playerDialog:resetTab()

    local tabNum = #self.allTabs
    local tabScale = 1
    if tabNum == 4 then
        tabScale = 1.1
    end
    local index = 0
    local posXTb = G_getIconSequencePosx(2, (G_VisibleSizeWidth - 20)/tabNum, G_VisibleSizeWidth / 2, tabNum)
    for k, v in pairs(self.allTabs) do
        v:setAnchorPoint(ccp(0.5,0.5))
        v:setScale(tabScale)
        v:setPosition(posXTb[k], G_VisibleSizeHeight - v:getContentSize().height / 2 - 87)
        if index == self.selectedTabIndex then
            v:setEnabled(false)
        end
        index = index + 1
    end

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    end

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum - 1)*20-9)
    end

    
    if self.tabType==1 then
        if base.medalSwitch == 1 then
          self.playerTab1=playerDialogTab1New:new()
        else
          self.playerTab1=playerDialogTab1:new()
        end
        self.layerTab1=self.playerTab1:init(self.layerNum,self.isGuide)
        self.bgLayer:addChild(self.layerTab1);

    elseif self.tabType==2 then
        self.playerTab2=playerDialogTab2:new(self)
        self.layerTab2=self.playerTab2:init(self.layerNum,self.isGuide)
        self.bgLayer:addChild(self.layerTab2);
        self.layerTab2:setPosition(ccp(0,0))
        self.layerTab2:setVisible(true)
        
        for k,v in pairs(self.allTabs) do
         if v:getTag()==1 then
            v:setEnabled(false)
            self.selectedTabIndex=1
            self:doUserHandler()
            
            
         else
            v:setEnabled(true)
         end
        end
        
    elseif self.tabType==3 then
        self.playerTab3=playerDialogTab3:new()
        self.layerTab3=self.playerTab3:init(self.layerNum,self)
        self.bgLayer:addChild(self.layerTab3);
        self.layerTab3:setPosition(ccp(0,0))
        self.layerTab3:setVisible(true)
        
        for k,v in pairs(self.allTabs) do
             if v:getTag()==2 then
                v:setEnabled(false)
                self.selectedTabIndex=2
                self:doUserHandler()
                
                
             else
                v:setEnabled(true)
             end
        end
    elseif self.tabType==4 then
        self.playerTab4=playerArmyUniformDialogTab:new()
        self.layerTab4=self.playerTab4:init(self.layerNum,self)
        self.bgLayer:addChild(self.layerTab4)
        self.layerTab4:setPosition(ccp(0,0))
        self.layerTab4:setVisible(true)
        for k,v in pairs(self.allTabs) do
            if v:getTag()==3 then
                v:setEnabled(false)
                self.selectedTabIndex=3
                self:doUserHandler()
            else
                v:setEnabled(true)
            end
        end
    end

    local honerLb = GetTTFLabel(getlocal("currentMedal",{bagVoApi:getItemNumId(19)}),G_textSize);
     honerLb:setAnchorPoint(ccp(0.5,0.5));
     honerLb:setPosition(ccp(310,50));
     self.bgLayer:addChild(honerLb,1);
     honerLb:setTag(23)
     honerLb:setVisible(false)

        
    
    
    
    --[[
    local function callBack()
        
        
        

    end
    
    local callFunc=CCCallFunc:create(callBack)
    local delayAction=CCDelayTime:create(0.5)
    local seq=CCSequence:createWithTwoActions(delayAction,callFunc)
    self.bgLayer:runAction(seq) 
    ]]
    
    
end

--设置对话框里的tableView
function playerDialog:initTableView()
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state and state ~= "false" and taskCfg.type == "jq12" and armyUniformVoApi:checkOpen() == false then
        chapterTaskVoApi:setGuideState(true,taskCfg,11)
        chapterTaskVoApi:startCurStep()
    end
    local medalIsOpen = medalVoApi:isOpenMedal()
    if state and state ~= "false" and taskCfg.type == "jq10" and (playerVoApi:getPlayerLevel() < medalVoApi:getShowLevel() or medalIsOpen == 0) then
        chapterTaskVoApi:setGuideState(true,taskCfg,3)
        chapterTaskVoApi:startCurStep()
    end
    
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20)
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setVisible(false)

    self.tv:setMaxDisToBottomOrTop(120)

    if self.isShowPhoto==true then
        G_showPlayerPhotoDialog(self.layerNum+1)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function playerDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       if self.selectedTabIndex==0 then
           return 4
       elseif self.selectedTabIndex==1 then
            return SizeOfTable(skillVoApi:getAllSkills())
       elseif self.selectedTabIndex==2 then
            return SizeOfTable(self.dataSource)
       end

   elseif fn=="tableCellSizeForIndex" then
       local tmpSize

        if self.selectedTabIndex==0 then
            if idx==0 then
                tmpSize=CCSizeMake(400,180)
            
            else
                tmpSize=CCSizeMake(400,150)
            end
        elseif self.selectedTabIndex==1 then
            tmpSize=CCSizeMake(400,150)

        else
            tmpSize=CCSizeMake(400,150)
        end
         
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
       local rect = CCRect(0, 0, 50, 50);
       local capInSet = CCRect(20, 20, 10, 10);
       local function cellClick(hd,fn,idx)
           --return self:cellClick(idx)
       end
       
       
       local hei =0
       if self.selectedTabIndex==0 then
           if idx==0 then
                    hei=180
                else
                    hei=150
                end
       else
       
            hei=150     
       
       end
       local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
       backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, hei))
       backSprie:ignoreAnchorPointForPosition(false);
       backSprie:setAnchorPoint(ccp(0,0));
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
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

--点击tab页签 idx:索引
function playerDialog:tabClick(idx)
    if idx == 1 and newGuidMgr:isNewGuiding() and newGuidMgr:checkIfForBidSelectPlayerTab() == true then
        do return end
    end
    PlayEffect(audioCfg.mouseClick)
    local sp3= self.bgLayer:getChildByTag(23)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:doUserHandler()
        else
            v:setEnabled(true)
        end
    end
    
    if idx==1 then
        newGuidMgr:toNextAfterSelectPlayerTab2()
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==46)then
            otherGuideMgr:toNextStep()
        end

        if littleHelperGuide and littleHelperGuide:isNewGuiding() then  --小助手引导
            littleHelperGuide:toNextStep()
        end
        
        if base.nbSkillOpen == 0 then
            sp3:setVisible(true)
        else
            sp3:setVisible(false)
        end
    elseif idx==0 then
        if littleHelperGuide and littleHelperGuide:isNewGuiding() then  --小助手引导
            littleHelperGuide:toNextStep()
        end
        sp3:setVisible(false)
    elseif idx==2 then
        sp3:setVisible(false)
    elseif idx==3 then
        sp3:setVisible(false)
    end

    local function initLayer(k)
        if self["layerTab"..k]==nil then
            if k == 1 then
                self["playerTab"..k]=playerDialogTab1New:new()
            elseif k == 2 then
                self["playerTab"..k]=playerDialogTab2:new(self)
            elseif k == 3 then
                self["playerTab"..k]=playerDialogTab3:new()
            elseif k == 4 then
                self["playerTab"..k]=playerArmyUniformDialogTab:new() 
            end
            self["layerTab"..k]=self["playerTab"..k]:init(self.layerNum)
            self.bgLayer:addChild(self["layerTab"..k])
        end
    end

    local targetIdx = idx + 1

    initLayer(targetIdx)

    for k,v in pairs(self.allTabs) do
        if self["layerTab"..k] then
            if targetIdx == k then
                self["layerTab"..k]:setVisible(true)
                self["layerTab"..k]:setPosition(ccp(0,0))
            else
                self["layerTab"..k]:setPosition(ccp(999333,0))
                self["layerTab"..k]:setVisible(false)
            end
        end
    end
    if self.selectedTabIndex==1 then
        self.tv:setPosition(ccp(30,160))
    else
        self.tv:setPosition(ccp(30,30))
    end
    if self.selectedTabIndex==0 then
        if self.playerTab2 then
            self.playerTab2:removeGuied()
        end
        G_closeAllSmallDialog()
    elseif self.selectedTabIndex==1 then
        if self.playerTab1 then
            self.playerTab1:removeGuied()
        end
        if self.playerTab2 then
            self.playerTab2:recordPoint()
        end
    elseif self.selectedTabIndex==2 then
        if self.playerTab1 then
            self.playerTab1:removeGuied()
        end
        if self.playerTab2 then
            self.playerTab2:removeGuied()
        end
        G_closeAllSmallDialog()
    end
    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function playerDialog:doUserHandler()
    if self.selectedTabIndex == 1 and base.nbSkillOpen==1 then
        self.panelLineBg:setVisible(true)
        self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-66+100))
        self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-190-200))
    else
        if self.selectedTabIndex == 2 then
            self.panelLineBg:setVisible(false)
        else
            self.panelLineBg:setVisible(true)
        end
        self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-66))
        self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-190))
    end
end

--点击了cell或cell上某个按钮
function playerDialog:cellClick(idx)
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

function playerDialog:tick()
    
    if self.selectedTabIndex==0 and self.playerTab1~=nil then
        self.playerTab1:tick()

    elseif self.selectedTabIndex==1 and base.nbSkillOpen == 0 then
        local honerLb = self.bgLayer:getChildByTag(23);
         honerLb=tolua.cast(honerLb,"CCLabelTTF")
         honerLb:setString(getlocal("currentMedal",{bagVoApi:getItemNumId(19)}))

    elseif self.selectedTabIndex==2 and self.playerTab3~=nil then 
        self.playerTab3:tick()
    elseif self.selectedTabIndex == 3 and self.playerTab4 ~= nil then
        self.playerTab4:tick()
    end
    
end

function playerDialog:dispose()
    self.expandIdx=nil
    if self.playerTab1~=nil then
        self.playerTab1:dispose()
    end
    if self.playerTab2~=nil then
        self.playerTab2:dispose()
    end
    if self.playerTab3~=nil then
        self.playerTab3:dispose()
    end
    if self.playerTab4~=nil then
        self.playerTab4:dispose()
    end
    
    
    
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    self.layerTab4=nil
    
    self.playerTab1=nil
    self.playerTab2=nil
    self.playerTab3=nil
    self.playerTab4=nil

    self.enTime=nil
    
    self.dataSource=nil
    self.tableCell3=nil
    self.tableCellItem3=nil
    self.recordPoint1=nil
    self.recordPoint2=nil
    self.recordPoint3=nil
    self=nil

    if G_getCache("hcgc_task_guid9")=="true" then
        hcgcGuide:toNextStep(9, 11, "hcgc_task_guid9")
    end
end




