allianceSkillDialog=commonDialog:new()

function allianceSkillDialog:new(tabType,layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.layerNum=layerNum
    self.expandHeight2=G_VisibleSize.height-140
    self.normalHeight2=130
    self.extendSpTag2=113
    self.header2Tb={}
    self.requires={}
   
    return nc
end

--设置或修改每个Tab页签
function allianceSkillDialog:resetTab()

    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end    
    
end


--设置对话框里的tableView
function allianceSkillDialog:initTableView()
    self.allianceLv=allianceVoApi:getSelfAlliance().level
    local function callBack2(...)
       return self:eventHandler2(...)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(self.bgLayer:getContentSize().width-50,G_VisibleSize.height-155),nil)
    --self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,40))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50,self.bgLayer:getContentSize().height-120))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,30))

    local function refresh()
      if self.tv then
           local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
      end
    end
    eventDispatcher:addEventListener("allianceSkillDialog.refreshTv",refresh)
end
--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function allianceSkillDialog:eventHandler2(handler,fn,idx,cel)
if fn=="numberOfCellsInTableView" then
           local num=SizeOfTable(allianceSkillCfg)+1;
           return num

   elseif fn=="tableCellSizeForIndex" then
       local tmpSize
       if self.expandIdx["k"..idx]~=nil then
          tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-60,self.expandHeight2)
       else
          tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-60,self.normalHeight2)
       end
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
        
       local cell=CCTableViewCell:new()
       cell:autorelease()
       
       local expanded=false
       if self.expandIdx["k"..idx]==nil then
             expanded=false
       else
             expanded=true
       end
       if expanded then
            cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.expandHeight2))
       else
            cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.normalHeight2))
       end
       local rect = CCRect(0, 0, 50, 50);
       local capInSet = CCRect(65, 25, 1, 1);
       
       local function cellClick(hd,fn,idx)
           if G_checkClickEnable()==false then
                do
                    return
                end
           else
                base.setWaitTime=G_getCurDeviceMillTime()
           end
           return self:cellClick(idx)
       end
       
       local bgName="panelItemBg.png"
       if idx==0 then
          bgName="CorpsLevel.png"
       end
       
       local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName(bgName,capInSet,cellClick)
       backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.normalHeight2-4))
       backSprie:ignoreAnchorPointForPosition(false);
       backSprie:setAnchorPoint(ccp(0,0));
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
       backSprie:setPosition(ccp(0,cell:getContentSize().height-backSprie:getContentSize().height));
       cell:addChild(backSprie,1)
       
       self.header2Tb[idx+1]=backSprie

       local iconName=nil
       local nameAndLvStr=nil
       if idx==0 then
          iconName="alliance_icon.png"
           if allianceVoApi:getSelfAlliance().level>=allianceVoApi:getMaxLevel() then
            nameAndLvStr=getlocal("alliance_scene_level").."("..getlocal("alliance_lvmax")..")"
          else
            nameAndLvStr=getlocal("alliance_scene_level").."("..G_LV()..allianceVoApi:getSelfAlliance().level..")"
          end

       else
          iconName=allianceSkillCfg[idx].imageName
          local skillLv=allianceSkillVoApi:getAllSkills()[idx].level
          if skillLv>=allianceVoApi:getMaxLevel() then
             nameAndLvStr=getlocal(allianceSkillCfg[idx].name).."("..getlocal("alliance_lvmax")..")"
          else
            nameAndLvStr=getlocal(allianceSkillCfg[idx].name).."("..G_LV()..skillLv..")"
          end
          if allianceSkillCfg[idx].sid=="99" then
             nameAndLvStr=getlocal(allianceSkillCfg[idx].name)
          end
       end

       local iconSp=CCSprite:createWithSpriteFrameName(iconName)
       iconSp:setAnchorPoint(ccp(0,0.5))
       iconSp:setPosition(ccp(10,backSprie:getContentSize().height/2))
       backSprie:addChild(iconSp)

       local nameLb=GetTTFLabelWrap(nameAndLvStr,G_t4,CCSizeMake(24*18,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
       nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,backSprie:getContentSize().height-30)
       nameLb:setAnchorPoint(ccp(0,0.5));
       -- nameLb:setColor(G_ColorGreen)
       nameLb:setTag(9)
       backSprie:addChild(nameLb,2)
       
       if idx~=0 then
           if tonumber(allianceSkillCfg[idx].allianceUnlockLevel)<=allianceVoApi:getSelfAlliance().level then
                
                local skillLv,curExp,curMaxExp,percent=allianceSkillVoApi:getSkillLvAndExpAndPerById(idx)
                if allianceSkillCfg[idx].sid=="99" then
                    AddProgramTimer(backSprie,ccp(backSprie:getContentSize().width/2,40),10,11,"","skillBg.png","skillBar.png",11)
                    local ccprogress=backSprie:getChildByTag(10)
                    ccprogress=tolua.cast(ccprogress,"CCProgressTimer")
                    ccprogress:setPercentage(percent)
                else
                  local programTimerStr=curExp.."/"..curMaxExp
                  if allianceSkillVoApi:getAllSkills()[idx] and allianceSkillVoApi:getAllSkills()[idx].level and allianceSkillVoApi:getAllSkills()[idx].level>=allianceVoApi:getMaxLevel() then
                        programTimerStr=getlocal("alliance_lvmax")
                  end
                   AddProgramTimer(backSprie,ccp(backSprie:getContentSize().width/2,40),10,11,programTimerStr,"skillBg.png","skillBar.png",11)
                   local ccprogress=backSprie:getChildByTag(10)
                   ccprogress=tolua.cast(ccprogress,"CCProgressTimer")
                   ccprogress:setPercentage(percent)
                end

                
           else

              local unlockLb=GetTTFLabelWrap(getlocal("alliance_skillUnlockLv",{allianceSkillCfg[idx].allianceUnlockLevel}),G_t12,CCSizeMake(24*16,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
               unlockLb:setPosition(ccp(20+iconSp:getContentSize().width,40))
               -- unlockLb:setColor(G_ColorRed)
               unlockLb:setAnchorPoint(ccp(0,0.5))
               backSprie:addChild(unlockLb,2)

           end
       else
           local allianceLv,curExp,curMaxExp,percent =allianceVoApi:getLvAndExpAndPer()
           local timerStr=""
           if allianceVoApi:getSelfAlliance().level>=allianceVoApi:getMaxLevel() then
               timerStr=getlocal("alliance_lvmax")
           else
               timerStr=curExp.."/"..curMaxExp
           end
           AddProgramTimer(backSprie,ccp(backSprie:getContentSize().width/2,40),10,11,timerStr,"skillBg.png","skillBar.png",11)
           local ccprogress=backSprie:getChildByTag(10)
           ccprogress=tolua.cast(ccprogress,"CCProgressTimer")
           ccprogress:setPercentage(percent)
       end

       --显示加减号
       local btn
       if expanded==false then
           btn=CCSprite:createWithSpriteFrameName("moreBtn.png")
       else
           btn=CCSprite:createWithSpriteFrameName("lessBtn.png")
       end
       btn:setAnchorPoint(ccp(0,0))
       btn:setPosition(ccp(backSprie:getContentSize().width-10-btn:getContentSize().width,5))
       backSprie:addChild(btn)
       btn:setTag(self.extendSpTag2)

       -- 如果锁定
       local skillCfg=allianceSkillCfg[idx]
       if allianceSkillVoApi:getSillIsLock(skillCfg and skillCfg.sid or 0)==1 then
          local lockBtn=CCSprite:createWithSpriteFrameName("LockIcon.png")
           lockBtn:setAnchorPoint(ccp(1,0))
           lockBtn:setPosition(ccp(backSprie:getContentSize().width-10-lockBtn:getContentSize().width-15,5))
           backSprie:addChild(lockBtn,10)
       end
       
       if expanded==true then --显示展开信息
           
          local function touchHander()
          
          end
          local rect = CCRect(0, 0, 50, 50);
          local capInSet = CCRect(40, 40, 10, 10);
          local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,touchHander)
          exBg:setAnchorPoint(ccp(0,0))
          exBg:setContentSize(CCSize(580,self.expandHeight2-self.normalHeight2-150-20-30))
          exBg:setPosition(ccp(0,4))
          exBg:setTag(2)
          cell:addChild(exBg)

           local desStr=nil
           if idx==0 then
              desStr=getlocal("alliance_des")
           else
              desStr=getlocal(allianceSkillCfg[idx].description)
           end
           
           local labelSize = CCSize(370, 0);
           
           local desLbTip1=GetTTFLabelWrap(getlocal("alliance_skillTip"),G_t4,CCSizeMake(21*7,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
           desLbTip1:setPosition(ccp(20,self.expandHeight2-self.normalHeight2-80-15))
           -- desLbTip1:setColor(G_ColorYellowPro)
           desLbTip1:setAnchorPoint(ccp(0,0.5))
           exBg:addChild(desLbTip1,2)

            local desSize=21
            if G_getCurChoseLanguage()=="ru" then
                desSize=18
            end
           local desLb=GetTTFLabelWrap(desStr,G_t6,labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
           desLb:setPosition(desLbTip1:getPositionX()+desLbTip1:getContentSize().width+10,self.expandHeight2-self.normalHeight2-80-15);
           desLb:setAnchorPoint(ccp(0,0.5));
           exBg:addChild(desLb,2)
           --[[
           local desLbTip2=GetTTFLabel(getlocal("alliance_donateTip"),21)
           desLbTip2:setPosition(ccp(20,exBg:getContentSize().height+25))
           desLbTip2:setColor(G_ColorYellowPro)
           desLbTip2:setAnchorPoint(ccp(0,0))
           exBg:addChild(desLbTip2,2)
           
           local desLb2=GetTTFLabelWrap(getlocal("alliance_skillNotice"),21,labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
           desLb2:setPosition(desLbTip2:getPositionX()+desLbTip2:getContentSize().width+10,exBg:getContentSize().height);
           desLb2:setAnchorPoint(ccp(0,0));
           --desLb2:setColor(G_ColorGreen)
           exBg:addChild(desLb2,2)
           ]]
           require "luascript/script/componet/allianceDonate"
           local aDonate=allianceDonate:new()
           aDonate:create(exBg,idx,self.layerNum,self.tv)
           self.requires[idx+1]=aDonate
 
       end

       return cell;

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
function allianceSkillDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
         else
            v:setEnabled(true)
         end
    end
    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function allianceSkillDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function allianceSkillDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,self.normalHeight2)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight2)
        end
    end
end

function allianceSkillDialog:tick()
    for k,v in pairs(self.requires) do
            if self.expandIdx["k"..k-1]~=nil then
                v:tick()
            end
        end
        
        if self.tv and self.allianceLv~=allianceVoApi:getSelfAlliance().level then
            self.tv:reloadData()
            self.allianceLv=allianceVoApi:getSelfAlliance().level
        end

        for k,v in pairs(self.header2Tb) do
            local timerSpriteLv=v:getChildByTag(10)

            local lvLb=v:getChildByTag(9)
            local nameAndLvStr=nil
            local lvmaxLb=v:getChildByTag(15)
            if timerSpriteLv~=nil then
                local lbPrNum=timerSpriteLv:getChildByTag(11)
                local skillLv,curExp,curMaxExp,percent=0,0,0,0
                if k==1 then
                    
                    skillLv,curExp,curMaxExp,percent =allianceVoApi:getLvAndExpAndPer()
                    if allianceVoApi:getSelfAlliance().level>=allianceVoApi:getMaxLevel() then
                      nameAndLvStr=getlocal("alliance_scene_level").."("..getlocal("alliance_lvmax")..")"
                    else
                      nameAndLvStr=getlocal("alliance_scene_level").."("..G_LV()..skillLv..")"
                    end

                else
                    skillLv,curExp,curMaxExp,percent=allianceSkillVoApi:getSkillLvAndExpAndPerById(k-1)
                    if skillLv>=allianceVoApi:getMaxLevel() then
                      nameAndLvStr=getlocal(allianceSkillCfg[k-1].name).."("..getlocal("alliance_lvmax")..")"
                    else
                      nameAndLvStr=getlocal(allianceSkillCfg[k-1].name).."("..G_LV()..skillLv..")"
                    end
                    if k==#self.header2Tb then
                      nameAndLvStr=getlocal(allianceSkillCfg[k-1].name)
                    end 
                end
                lvLb=tolua.cast(lvLb,"CCLabelTTF")
                lbPrNum=tolua.cast(lbPrNum,"CCLabelTTF")
                lvmaxLb=tolua.cast(lvmaxLb,"CCLabelTTF")
                timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
                lvLb:setString(nameAndLvStr)
                local str = curExp.."/"..curMaxExp
                if k==1 then
                    if allianceVoApi:getSelfAlliance().level>=allianceVoApi:getMaxLevel() then
                        str=getlocal("alliance_lvmax")
                    end
                else
                    if allianceSkillVoApi:getAllSkills()[k-1] and allianceSkillVoApi:getAllSkills()[k-1].level and allianceSkillVoApi:getAllSkills()[k-1].level>=allianceVoApi:getMaxLevel() then
                        str=getlocal("alliance_lvmax")
                    end
                end
                if k==#self.header2Tb then
                    str=""
                end
                lbPrNum:setString(str)
                timerSpriteLv:setPercentage(percent)
            end

        end

end

function allianceSkillDialog:dispose()
  eventDispatcher:removeEventListener("allianceSkillDialog.refreshTv",self.refreshOneKeyDonate)
    self.expandIdx=nil
    self=nil
end




