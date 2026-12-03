acHuoxianmingjiangHeroInfoDialog = {}

function acHuoxianmingjiangHeroInfoDialog:new(hid,heroProductOrder)
	local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.heroHid = hid
    self.heroProductOrder = heroProductOrder
    return nc
end

function acHuoxianmingjiangHeroInfoDialog:init(bgSrc,layerNum,inRect,size,titleStr)
	-- base:setWait()
	self.layerNum=layerNum
	self.dialogLayer=CCLayer:create()

	local function tmpFunc()      
    end
    local forbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
    forbidBg:setContentSize(CCSizeMake(640,G_VisibleSizeHeight))
    forbidBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))

    forbidBg:setTouchPriority(-(layerNum-1)*20-1)
    forbidBg:setOpacity(200)
    self.dialogLayer:addChild(forbidBg)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.bgLayer=dialogBg
    self.bgSize = size

    dialogBg:ignoreAnchorPointForPosition(false)
    dialogBg:setAnchorPoint(CCPointMake(0.5,0.5))
    dialogBg:setPosition(CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    dialogBg:setContentSize(size)

    if titleStr~=nil then
        if G_getCurChoseLanguage() == "de" or G_getCurChoseLanguage() == "en" or G_getCurChoseLanguage() =="in" or G_getCurChoseLanguage() =="thai"  or G_getCurChoseLanguage() =="ru" or G_getCurChoseLanguage()=="pt" or G_getCurChoseLanguage()=="fr" then
          self.titleLabel = GetTTFLabelWrap(titleStr,33,CCSizeMake(dialogBg:getContentSize().width-220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
        else
          self.titleLabel = GetTTFLabel(titleStr,40)
        end
        self.titleLabel:setPosition(ccp(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height-40))
        dialogBg:addChild(self.titleLabel,2);
     end

     local function close()
     	PlayEffect(audioCfg.mouseClick)    
      return self:close()
     end
     local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil)
     closeBtnItem:setPosition(0, 0)
     closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
  	dialogBg:addChild(self.closeBtn)

  	-- 添加icon
  	local heroIcon = heroVoApi:getHeroIcon(self.heroHid,self.heroProductOrder)
    heroIcon:setPosition(ccp(115,size.height-150))
    heroIcon:setScale(0.8)
    self.bgLayer:addChild(heroIcon)

    -- 添加nameLabel
    local heroName = GetTTFLabel(heroVoApi:getHeroName(self.heroHid),30)
    heroName:setAnchorPoint(ccp(0,0))
    heroName:setColor(heroVoApi:getHeroColor(self.heroProductOrder))
    heroName:setPosition(ccp(250,size.height-150))
    self.bgLayer:addChild(heroName)

    -- 添加等级
    local heroLevel = GetTTFLabel(getlocal("scheduleChapter",{"Lv.1",tostring(heroCfg.heroLevel[self.heroProductOrder])}),25)
    heroLevel:setAnchorPoint(ccp(0,0))
    heroLevel:setPosition(ccp(250,size.height-200))
    self.bgLayer:addChild(heroLevel)

  	local function itemTouch()
  		if G_checkClickEnable()==false then
      		return
    	end

    	PlayEffect(audioCfg.mouseClick)

    	local td=smallDialog:new()

        -- 获取hero描述lable的高度，动态的传给smallDialog
    	local lable = GetTTFLabelWrap(heroVoApi:getHeroDes(self.heroHid),25,CCSize(400, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    
    	local dialog=td:initHeroInfo("PanelPopup.png",CCSizeMake(500,200+lable:getContentSize().height+25+60),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{hid=self.heroHid,productOrder=self.heroProductOrder,level=1},28,tabColor)
        sceneGame:addChild(dialog,self.layerNum+1)        
  	end	
    
    if tonumber(RemoveFirstChar(self.heroHid)) > 100 then
      	-- 添加英雄信息按钮
        local heroInfoItem = GetButtonItem("hero_infoBtn.png","hero_infoBtn.png","hero_infoBtn.png",itemTouch,nil,nil,nil)
        local menu = CCMenu:createWithItem(heroInfoItem)
        menu:setPosition(ccp(500,size.height-160))
        menu:setTouchPriority(-(self.layerNum-1)*20-4)
        --self.bgLayer:addChild(menu)
    end

    -- 添加光亮线
    local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png");
  	lineSp:setAnchorPoint(ccp(0,0));
  	lineSp:setPosition(ccp(10,size.height-250));
  	self.bgLayer:addChild(lineSp,1)

  	-- 添加技能
    local atb=self:getAddBuffTb(self.heroHid,self.heroProductOrder)
  	local tb={atk={icon="attributeARP.png",lb={getlocal("dmg"),}},
            hlp={icon="attributeArmor.png",lb={getlocal("hlp"),}},
            hit={icon="skill_01.png",lb={getlocal("sample_skill_name_101"),}},
            eva={icon="skill_02.png",lb={getlocal("sample_skill_name_102"),}},
            cri={icon="skill_03.png",lb={getlocal("sample_skill_name_103"),}},
            res={icon="skill_04.png",lb={getlocal("sample_skill_name_104"),}},
            first={icon="positiveHead.png",lb={getlocal("firstValue"),}},
            critDmg={icon="skill_110.png",lb={getlocal("property_critDmg"),}},
            decritDmg={icon="skill_111.png",lb={getlocal("property_decritDmg"),}},
           }
  self.adTb = {}
  for k,v in pairs(heroListCfg[self.heroHid].heroAtt) do
      table.insert( self.adTb, k )
  end
  self.lbTb1={}
  for i=1,SizeOfTable(heroListCfg[self.heroHid].heroAtt) do
      local attackSp = CCSprite:createWithSpriteFrameName(tb[self.adTb[i]].icon)
      local iconScale= 50/attackSp:getContentSize().width
      attackSp:setAnchorPoint(ccp(0,0.5))
      local width=i%2
      local chanWidth=230
      if width==0 then
          width=2
          chanWidth=chanWidth+30
      end
      attackSp:setPosition(ccp(-170+chanWidth*width,size.height-210-math.ceil(i/2)*75))
      self.bgLayer:addChild(attackSp,2)
      attackSp:setScale(iconScale)

     local lbSize=40
    if G_isLongLanguage() then
        lbSize=28
    end

      local strLb1=GetTTFLabel(tb[self.adTb[i]].lb[1],lbSize)
      strLb1:setAnchorPoint(ccp(0,0.5))
      strLb1:setPosition(ccp(attackSp:getContentSize().width+10,attackSp:getContentSize().height/2))
      attackSp:addChild(strLb1)

      local strLb2=GetTTFLabel("+"..atb[self.adTb[i]].."%",lbSize)
      strLb2:setAnchorPoint(ccp(0,0.5))
      strLb2:setPosition(ccp(attackSp:getContentSize().width+10+strLb1:getContentSize().width+5,attackSp:getContentSize().height/2))
      attackSp:addChild(strLb2)
      self.lbTb1[i]=strLb2
  end
  self:initTableView()
	self.dialogLayer:addChild(self.bgLayer)
	return self.dialogLayer
end

function acHuoxianmingjiangHeroInfoDialog:initTableView()    
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=430;
    local equipOpenLv=base.heroEquipOpenLv or 30
    if base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv then
        height=480
    end
    local num = SizeOfTable(heroListCfg[self.heroHid].heroAtt)
    if num>4 then
        height=height+math.ceil((num-4)/2)*70
    end
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-height),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv)

    self.tv:setMaxDisToBottomOrTop(120)

end

function acHuoxianmingjiangHeroInfoDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return SizeOfTable(heroListCfg[self.heroHid].skills)
   elseif fn=="tableCellSizeForIndex" then
      local tmpSize
      if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="in" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="fr" then
        tmpSize=CCSizeMake(400,200)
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
       end
       local hei
       if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="in" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="fr" then
          hei=200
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

       local sid =heroListCfg[self.heroHid].skills[idx+1][1]

       local iconStr,addStr= heroVoApi:getSkillIconBySid(sid)
       local icon = CCSprite:createWithSpriteFrameName(iconStr)
       icon:setAnchorPoint(ccp(0,0.5))
       icon:setPosition(ccp(10,backSprie:getContentSize().height/2))
       backSprie:addChild(icon)
       if addStr ~= nil then
           local addIcon = CCSprite:createWithSpriteFrameName(addStr)
           addIcon:setAnchorPoint(ccp(1,0))
           addIcon:setPosition(ccp(icon:getContentSize().width -2,2))
           icon:addChild(addIcon)
       end

       local sid = heroListCfg[self.heroHid].skills[idx+1][1]
       local lvStr,value = self:getHeroSkillLvAndValue(self.heroHid,sid,self.heroProductOrder)

       local titleStrHeight = G_getLS(20,35)
       local lableStrHeight = G_getLS(100,135)
       local greSize =G_getLS(25,20)
       local descSize=G_getLS(22,18)
       local heroSkillId = heroListCfg[self.heroHid].skills[idx+1][1]
       local heroVoTmp = {hid=self.heroHid, productOrder=self.heroProductOrder, skillLv = 1}
       local lbTB={
        {str=getlocal(heroSkillCfg[heroSkillId].name)..lvStr,size=greSize,pos={140,backSprie:getContentSize().height-titleStrHeight},aPos={0,0.5},color=G_ColorGreen},
        {str=heroVoApi:getHeroSkillDescStr(heroSkillId,heroVoTmp,heroVoTmp),size=descSize,pos={140,backSprie:getContentSize().height-lableStrHeight},aPos={0,0.5},},

       }
       for k,v in pairs(lbTB) do
         local strLb=GetTTFLabelWrap(v.str,v.size,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
         if v.aPos then
            strLb:setAnchorPoint(ccp(v.aPos[1],v.aPos[2]))
         end
         if v.color then
            strLb:setColor(v.color)
         end
         strLb:setPosition(ccp(v.pos[1],v.pos[2]-8))
         backSprie:addChild(strLb)
       end

       if idx+1 >self.heroProductOrder then

       local function touchLuaSpr( ... )           
       end
       local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
        touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
        local rect=CCSizeMake(backSprie:getContentSize().width,backSprie:getContentSize().height)
        touchDialogBg:setContentSize(rect)
        touchDialogBg:setOpacity(200)
        touchDialogBg:setPosition(getCenterPoint(backSprie))
        backSprie:addChild(touchDialogBg,4)

        
        local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(20, 20, 10, 10),function ()end)
         titleBg:setContentSize(CCSizeMake(120,100))
         titleBg:setPosition(ccp(60,backSprie:getContentSize().height/2))
         backSprie:addChild(titleBg)

         local numLabel = GetTTFLabel(tostring(idx+1),30)
         titleBg:addChild(numLabel)
         numLabel:setPosition(titleBg:getContentSize().width/2-15,titleBg:getContentSize().height/2+20)
         numLabel:setColor(G_ColorRed)

         local spriteStar = CCSprite:createWithSpriteFrameName("StarIcon.png")
         titleBg:addChild(spriteStar)
         spriteStar:setPosition(titleBg:getContentSize().width/2+15,titleBg:getContentSize().height/2+20)
         spriteStar:setScale(0.8)

            local unLockLb =30
            if G_getCurChoseLanguage() =="ru" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="fr" then
                unLockLb =unLockLb-15
            end
         local lockLabel = GetTTFLabel(getlocal("activity_fbReward_unlock"),unLockLb)
         titleBg:addChild(lockLabel)
         lockLabel:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2-20)
         lockLabel:setColor(G_ColorRed)        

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

function acHuoxianmingjiangHeroInfoDialog:getHeroSkillLvAndValue(hid,sid,productOrder)

  local skillsCfg={}
  for k,v in pairs(heroListCfg[hid].skills) do
    if v[1]==sid then
      skillsCfg=v
      break
    end
  end
  local level = 0
  local lvStr = G_LV()..level.."/"..skillsCfg[2][productOrder]
  if level==0 then
    level=1
    lvStr=G_LV()..level
  end
  
  local value=1*heroSkillCfg[sid].attValuePerLv*100
  local valueStr=heroVoApi:formatAttValueByType(sid,value,true)

  return lvStr,valueStr
end



function acHuoxianmingjiangHeroInfoDialog:getAddBuffTb(hid,productOrder)
  local tb = {}
  for k,v in pairs(heroListCfg[hid].heroAtt) do
      tb[k]=v[1]*productOrder+v[2]*1
  end

    return tb
end

function acHuoxianmingjiangHeroInfoDialog:close()
	self.dialogLayer:removeFromParentAndCleanup(true)
	self.closeBtn = nil
	self.layerNum = nil
	self.dialogLayer = nil
	self.titleLabel = nil
	self.bgSize = nil
	self.bgLayer = nil
	self.heroHid = nil
  self.adTb = nil
  self.lbTb1 = nil
end
