selectHeroDialog={}

function selectHeroDialog:new()
    local nc={
      bgLayer=nil,             --背景sprite
      dialogLayer,         --对话框层
      closeBtn,
      tv,
      mylayerNum,
      bgSize,
      isTouch,
      isUseAmi,
      isMoved,
      keyTable,
      tankTable,
      cellHeight,
      slider,
      totalTroops,
      hei,
      myCell,
      myTouchSp,
      selectedSp,
      topforbidSp, --顶端遮挡层
      bottomforbidSp, --底部遮挡层

    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end
--type:类型 1是防守板子的选择面板 2进攻 3关卡 layerNum:层数 callBack:确定按钮回调

function selectHeroDialog:showselectHeroDialog(type,layerNum,callBack)
    base:setWait()
    self.rowNum=0

    if type==7 or type==8 or type==9 then
        self.heroList=heroVoApi:getCanSetHeroList()
    elseif type==11 then
        self.heroList=heroVoApi:getCanSetBestHeroListExpedition()
    elseif type==13 or type==14 or type==15 then
        self.heroList=heroVoApi:getWorldWarCanSetHeroList()
    elseif type==21 or type==22 or type==23 then
        self.heroList=heroVoApi:getPlatWarCanSetHeroList()
    elseif type==24 or type==25 or type==26 then
        self.heroList=heroVoApi:getServerWarLocalCanSetHeroList(type)
    elseif type==G_troopType_platWarTroop1 or type==G_troopType_platWarTroop2 or type==G_troopType_platWarTroop3 then
        self.heroList = heroVoApi:getPlatWarCanSetBestHeroList()
    elseif type>=G_troopType_defenceEnemy_troop1 and type<=G_troopType_defenceEnemy_troop4 then
        self.heroList = heroVoApi:getDefenceEnemyCanSetHeroList()
    elseif type==G_FIGHT_TYPE_rewourceWar1 or type==G_FIGHT_TYPE_rewourceWar2 or type==G_FIGHT_TYPE_rewourceWar3 then
        self.heroList=heroVoApi:getResWarCanSetBestHeroList()
    elseif type==G_FIGHT_TYPE_crossDrill1 or type==G_FIGHT_TYPE_crossDrill2 or type==G_FIGHT_TYPE_crossDrill3 then
        self.heroList=heroVoApi:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_crossDrill1,3,true)
    elseif type==G_FIGHT_TYPE_tradeWar_pTrade1 or type==G_FIGHT_TYPE_tradeWar_pTrade2 or type==G_FIGHT_TYPE_tradeWar_pTrade3 or type==G_FIGHT_TYPE_tradeWar_pTrade4 or type==G_FIGHT_TYPE_tradeWar_pTrade5 then
        self.heroList=heroVoApi:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_tradeWar_pTrade1,5,true)
    elseif type==G_FIGHT_TYPE_tradeWar_aTrade1 or type==G_FIGHT_TYPE_tradeWar_aTrade2 or type==G_FIGHT_TYPE_tradeWar_aTrade3 then
        self.heroList=heroVoApi:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_tradeWar_aTrade1,3,true)
    elseif type==G_FIGHT_TYPE_tradeWar_aRob1 or type==G_FIGHT_TYPE_tradeWar_aRob2 or type==G_FIGHT_TYPE_tradeWar_aRob3 then
        self.heroList=heroVoApi:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_tradeWar_aRob1,3,true)
    elseif type==G_FIGHT_TYPE_trioWar1 or type==G_FIGHT_TYPE_trioWar2 or type==G_FIGHT_TYPE_trioWar3 then
        self.heroList=heroVoApi:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_trioWar1,3,true)
    elseif type==G_FIGHT_TYPE_hhzf1 or type==G_FIGHT_TYPE_hhzf2 or type==G_FIGHT_TYPE_hhzf3 then
        self.heroList=heroVoApi:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_hhzf1,3,true)
    elseif type==G_FIGHT_TYPE_hhzfb1 or type==G_FIGHT_TYPE_hhzfb2 or type==G_FIGHT_TYPE_hhzfb3 then
        self.heroList=heroVoApi:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_hhzfb1,3,true)
    else
        self.heroList=heroVoApi:getSelectHeroList()
    end
    self.selectCallBack=callBack

    
    if self.heroList~=nil then
        local count=SizeOfTable(self.heroList)
        self.rowNum=math.ceil(count/3)
    end

    self.mylayerNum=layerNum
    local td=selectHeroDialog:new()
    local dia=td:init(layerNum);
    base:cancleWait()
    
    

end


function selectHeroDialog:init(layerNum)
    self.dialogLayer=CCLayer:create();
    local tHeight=900;
    
    local function closeFun()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    self.bgLayer,self.dialogLayer,self.topForbidSp,self.bottomForbidSp=G_getSmallDialogBase(640, tHeight, "selectHero", closeFun, layerNum, 4)
    self:initTableView()
    return self.dialogLayer

end

--设置对话框里的tableView
function selectHeroDialog:initTableView()
    self.cellWidth = self.bgLayer:getContentSize().width-10
    self.cellHeight = 230
    self.tvHeight = self.bgLayer:getContentSize().height-50-15-15
    self.contentHeight = math.max(self.tvHeight, self.rowNum * self.cellHeight + self.cellHeight / 2) 
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,self.tvHeight),nil)
    self.tv:setTableViewTouchPriority((-(self.mylayerNum-1)*20-3))
    self.tv:setPosition(ccp(5,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function selectHeroDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return 1
   elseif fn=="tableCellSizeForIndex" then
       return CCSizeMake(600,self.contentHeight)
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()

       local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
       backSprie:setContentSize(CCSizeMake(self.cellWidth, self.contentHeight))
       backSprie:ignoreAnchorPointForPosition(false);
       backSprie:setAnchorPoint(ccp(0,0));
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority(-42)
       cell:addChild(backSprie,1)
       
       local numX=0
       local numY=0
       
       local function touch(object,name,tag)
            if self.tv:getIsScrolled()==true then
                do
                    return
                end
            end
            PlayEffect(audioCfg.mouseClick)
            local touchSp=cell:getChildByTag(tag)
            self.selectCallBack(self.heroList[tag].hid,self.heroList[tag].productOrder)
            self:close()
          
       end

       if self.heroList~=nil then
           for k,v in pairs(self.heroList) do
               
              local sy=self.contentHeight-100-numY*self.cellHeight-5
              local heroBkg=heroVoApi:getHeroIcon2(v.hid,v.productOrder,cell)
              heroBkg:setAnchorPoint(ccp(0.5,0.5));
              heroBkg:setTag(k)
              heroBkg:setScale(0.9)

              G_addSp(heroBkg, ccp(0,0), "troops_heroBkg_1.png", {anchorCcp=ccp(0,0), layerNum=self.mylayerNum, callFun=touch, touchNum=2, opacity=0, tag=k})

              local wid=G_getW(heroBkg)
              heroBkg:setPosition(22+wid*0.5+wid*numX+24*numX,sy)

               local function checkCallback()
                  if self.tv:getIsScrolled()==true then
                    do return end
                  end
                  PlayEffect(audioCfg.mouseClick)
                  smallDialog:showHeroInfoDialog("PanelPopup.png",CCSizeMake(600,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.mylayerNum+1,v)
               end
               local checkItem = GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,checkCallback,nil,getlocal("alliance_list_check_info"),G_troopsFSize)
               checkItem:setAnchorPoint(ccp(0.5,1))
               checkItem:setScale(0.8)
              local checkBtn=CCMenu:createWithItem(checkItem);
              checkBtn:setTouchPriority(-(self.mylayerNum-1)*20-2);
              checkBtn:setPosition(ccp(wid/2,0))
              heroBkg:addChild(checkBtn)

               numX=numX+1
               if numX>2 then
                  numX=0
                  numY=numY+1
               end
           end
       end
        
       self.myCell=cell

       return cell;
       
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--顶部和底部的遮挡层
function selectHeroDialog:resetForbidLayer()
   local tvX,tvY=self.tv:getPosition()
   self.bottomforbidSp:setContentSize(CCSizeMake(640,tvY))
end


function selectHeroDialog:close()

    self.dialogLayer:removeFromParentAndCleanup(true)

end



