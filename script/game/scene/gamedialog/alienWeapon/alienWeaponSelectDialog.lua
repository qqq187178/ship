alienWeaponSelectDialog=newSmallDialog:new()

function alienWeaponSelectDialog:new(callBack)
    local nc={}

    setmetatable(nc,self)
    self.__index=self

    nc.selectCallBack=callBack

    return nc
end
--type:类型 1是防守板子的选择面板 2进攻 3关卡 layerNum:层数 callBack:确定按钮回调

function alienWeaponSelectDialog:showSelectWeaponDialog(layerNum,callBack)
    base:setWait()

    local td = alienWeaponSelectDialog:new(callBack)
    local titleStr = getlocal("alienWeapon_wear_selectWeapon")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 600, height = 900, noTouch=true}
    td:init(params)

    base:cancleWait()
end

function alienWeaponSelectDialog:initContent()
    self.hei=0

    self.weaponList=alienWeaponVoApi:getWeaponListNotWeared()    
    if self.weaponList~=nil then
      local count=SizeOfTable(self.weaponList)
      local countR=0
      if count>6 then
        countR=count-6
      end
      self.hei=math.ceil(countR/3)
    end

    self:initTableView()
end

--设置对话框里的tableView
function alienWeaponSelectDialog:initTableView()
    local tvY = 20
    local tvH = self.bgLayer:getContentSize().height-110
    self.cellHeight=self.bgLayer:getContentSize().height-165-85
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-110),nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum-1)*20-3))
    self.tv:setPosition(ccp(30,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienWeaponSelectDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return 1
   elseif fn=="tableCellSizeForIndex" then
       return CCSizeMake(600,self.hei*230+self.cellHeight)
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
 
       local capInSet = CCRect(14, 14, 1, 1);
       local function cellClick(hd,fn,idx)
           --return self:cellClick(idx)
       end

       local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",capInSet,cellClick)
       backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.hei*230+self.cellHeight))
       backSprie:ignoreAnchorPointForPosition(false);
       backSprie:setAnchorPoint(ccp(0,0));
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority(-42)
       cell:addChild(backSprie,1)
       
       local numX=0
       local numY=0
       
       local function touch(object,fn,tag)
            -- if self.tv:getIsScrolled()==true then
            --     do
            --         return
            --     end
            -- end
            PlayEffect(audioCfg.mouseClick)
            self.selectCallBack("aw"..tag)
            self:close()
       end

       if self.weaponList~=nil then
            local jiange = (backSprie:getContentSize().width - 20 * 2)/3
            local startX,startY
            for k,v in pairs(self.weaponList) do
                startX = 20+jiange/2+jiange*numX
                startY = backSprie:getContentSize().height-(numY + 1)*230
                local weaponCfg = alienWeaponVoApi:getWeaponCfgById(v.id)
                local sprite = LuaCCSprite:createWithSpriteFrameName(alienWeaponVoApi:getWeaponIconBg(weaponCfg.color),touch)
                sprite:setAnchorPoint(ccp(0.5,0))
                sprite:setTag(tonumber(string.sub(v.id,3)))
          
                sprite:setIsSallow(false)
                sprite:setTouchPriority((-(self.layerNum-1)*20-3))

                sprite:setPosition(startX,startY + 100)
                sprite:setScale(1.2)
                backSprie:addChild(sprite,2)

                local awSp= CCSprite:createWithSpriteFrameName(alienWeaponVoApi:getWeaponPicById(v.id))
                if awSp == nil then
                    awSp = CCSprite:createWithSpriteFrameName("alienWeapon_aw1.png")
                end
                awSp:setAnchorPoint(ccp(0.5,0.5))
                awSp:setPosition(getCenterPoint(sprite))
                awSp:setScale((sprite:getContentSize().width - 10)/awSp:getContentSize().width)
                sprite:addChild(awSp)

                alienWeaponStoneVoApi:addStoneIconOnWeapon(sprite,v.id,1,2,3)
               
                local weaponLbName = GetTTFLabelWrap(alienWeaponVoApi:getWeaponName(v.id),G_getLS(20, 16),CCSizeMake(24*7,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                weaponLbName:setAnchorPoint(ccp(0.5,0.5))
                weaponLbName:setPosition(ccp(startX,startY + 80))
                backSprie:addChild(weaponLbName,2)
                weaponLbName:setColor(alienWeaponVoApi:getWeaponLbColorByCfg(nil,v.id))

                local function checkCallback()
                    -- if self.tv:getIsScrolled()==true then
                    --     do return end
                    -- end
                    -- PlayEffect(audioCfg.mouseClick)
                    smallDialog:showAlienWeaponInfoDialog(CCSizeMake(600,700),true,self.layerNum+1,v)
                end

                local checkSp = G_addSp(backSprie, ccp(startX,startY + 30), "BtnOkSmall.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.8, callFun=checkCallback, layerNum=self.layerNum, touchNum=3})
                G_addLb(backSprie, ccp(G_getPx(checkSp), G_getPy(checkSp)), getlocal("alliance_list_check_info"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=2})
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
function alienWeaponSelectDialog:resetForbidLayer()
   local tvX,tvY=self.tv:getPosition()
   self.bottomforbidSp:setContentSize(CCSizeMake(640,tvY))
end


function alienWeaponSelectDialog:close()
    self.dialogLayer:removeFromParentAndCleanup(true)
    self = nil
end



