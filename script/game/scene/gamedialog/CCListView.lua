CCListView={} -- 普通任务页签

function CCListView:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/ccListView.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc;

end
--doNotFlag标识是否当数据表data中的可选项只有1个时不弹出选择框
--selectShowDirect玩家选择的选项1靠左对齐,nil居中对齐,2靠右对齐
--tvPosType： 1=朝下否则为朝上
function CCListView:create(lbStr,data,callFun,layerNum,defaultIdx,idTb,bkgW,doNotFlag,selectShowDirect,tvPosType,params)
    local defaultStr = (defaultIdx and data[defaultIdx]) or getlocal("task_tab3_fb_lab8")
    local bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.callFun=callFun
    self.data=data
    self.idTb=idTb
    self.params = params
    self.fontSize = G_getLS(22,16)
    if self.params and self.params.fontSize then
        self.fontSize = self.params.fontSize
    end

    if self.params and self.params.notPopCallBack then  --不允许弹出时候的回调
        self.notPopCallBack = self.params.notPopCallBack
    end

    self.cellLen=SizeOfTable(data)

    
    local selectFlag = true--是否可进行选择（弹出选择框）
    if doNotFlag and doNotFlag == true and self.cellLen <= 1 and defaultIdx and self.data[defaultIdx] then
        selectFlag = false
    end

    local bkgW=bkgW or 200

    self.rowHeight = 38
    if self.params and self.params.rowHeight then
        self.rowHeight = self.params.rowHeight
    end
    self.tvW=selectFlag == true and (bkgW-4) or bkgW
    self.tvH=math.min(self.rowHeight*self.cellLen,200)

    local sx=0
    if lbStr then
        local descLb = GetTTFLabel(lbStr,G_getLS(25,20))
        descLb:setAnchorPoint(ccp(0,0))
        descLb:setPosition(ccp(sx,0))
        bgLayer:addChild(descLb)
        sx=descLb:getContentSize().width+5
    end

    local function touchHandler()
        self.tv:setVisible(false)
        self.tv:setPosition(ccp(9999,0))
        self.topSp:setPosition(ccp(9999,0))
        self.bottomSp:setPosition(ccp(9999,0))
        self.touchMask:setPosition(ccp(9999,0))  
    end
    local touchMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),touchHandler)
    touchMask:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchMask:setAnchorPoint(ccp(0,0))
    touchMask:setPosition(ccp(9999,0))
    touchMask:setOpacity(0)
    sceneGame:addChild(touchMask,self.layerNum)
    touchMask:setTouchPriority(-(self.layerNum-1)*20-12)
    touchMask:setIsSallow(true)
    self.touchMask=touchMask

    local function clkHandler(tag,object)
        if selectFlag == false then
            do return end
        end
        if self.notPopCallBack then
            local able = self.notPopCallBack()
            if able == false then
                do return end
            end
        end
        local posTb=bgLayer:convertToWorldSpace(ccp(sx+2,tvPosType==1 and -self.tvH or self.rowHeight))
        print("localToGlobal............",posTb.x,posTb.y)
        if self.tv:getPositionX()==9999 then
            self.tv:setPosition(posTb)
            self.topSp:setPosition(ccp(0,posTb.y+self.tvH))
            self.bottomSp:setPosition(ccp(0,posTb.y))
            self.touchMask:setPosition(ccp(0,0))
            self.tv:setVisible(true)
        else
            self.tv:setVisible(false)
            self.tv:setPosition(ccp(9999,0))
            self.topSp:setPosition(ccp(9999,0))
            self.bottomSp:setPosition(ccp(9999,0))
            self.touchMask:setPosition(ccp(9999,0))  
        end
    end
    local listBkg=LuaCCScale9Sprite:createWithSpriteFrameName(self:getPicName(1),CCRect(20, 20, 5, 5),clkHandler)
    listBkg:setContentSize(CCSizeMake(bkgW,self.rowHeight))
    listBkg:setPosition(ccp(sx,0))
    listBkg:setAnchorPoint(ccp(0,0))
    listBkg:setTouchPriority(-(self.layerNum-1)*20-11)
    listBkg:setTag(10)
    bgLayer:addChild(listBkg)

    if selectShowDirect and selectShowDirect == 1 then
        self.selectLb = GetTTFLabelWrap(defaultStr,self.fontSize,CCSizeMake(self.tvW-50,0),kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        self.selectLb:setAnchorPoint(ccp(0,0.5))
        self.selectLb:setPosition(ccp(10,self.rowHeight/2))
    elseif selectShowDirect and selectShowDirect == 2 then
        self.selectLb = GetTTFLabelWrap(defaultStr,self.fontSize,CCSizeMake(self.tvW-50,0),kCCTextAlignmentRight, kCCVerticalTextAlignmentCenter)
        self.selectLb:setAnchorPoint(ccp(1,0.5))
        self.selectLb:setPosition(ccp(self.tvW-10,self.rowHeight/2))
    else
        self.selectLb = GetTTFLabelWrap(defaultStr,self.fontSize,CCSizeMake(self.tvW-50,0),kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        self.selectLb:setAnchorPoint(ccp(0.5,0.5))
        self.selectLb:setPosition(ccp(self.tvW*0.5,self.rowHeight/2))
    end
    listBkg:addChild(self.selectLb)
    if self.params and self.params.lbPos1 then
        local tempx,tempy=self.selectLb:getPosition()
        self.selectLb:setPosition(ccpAdd(ccp(tempx,tempy),self.params.lbPos1))
    end
    if self.params and self.params.fcolorTb and self.params.fcolorTb[1] then
        self.selectLb:setColor(self.params.fcolorTb[1])
    end

    if selectFlag == true then
        local btn,menu,lb=G_getBtn(self:getPicName(2),self:getPicName(3),clkHandler,"",25,layerNum,listBkg)
        if self.params and self.params.rowHeight then
            btn:setAnchorPoint(ccp(1,0.5))
            menu:setPosition(ccp(bkgW-2,self.rowHeight/2))
        else
            btn:setAnchorPoint(ccp(1,0))
            menu:setPosition(ccp(bkgW-2,2))
        end
    end

    
    
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,self.tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-13)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setPosition(ccp(9999,0))
    self.tv:setVisible(false)
    sceneGame:addChild(self.tv,self.layerNum+1)

    local touchMask_top = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),touchHandler)
    touchMask_top:setContentSize(CCSizeMake(G_VisibleSizeWidth,300))
    touchMask_top:setAnchorPoint(ccp(0,0))
    touchMask_top:setPosition(ccp(9999,0))
    touchMask_top:setOpacity(0)
    sceneGame:addChild(touchMask_top,self.layerNum)
    touchMask_top:setTouchPriority(-(self.layerNum-1)*20-13)
    touchMask_top:setIsSallow(true)
    self.topSp=touchMask_top

    local touchMask_bottom = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),touchHandler)
    touchMask_bottom:setContentSize(CCSizeMake(G_VisibleSizeWidth,300))
    touchMask_bottom:setAnchorPoint(ccp(0,1))
    touchMask_bottom:setPosition(ccp(9999,0))
    touchMask_bottom:setOpacity(0)
    sceneGame:addChild(touchMask_bottom,self.layerNum)
    touchMask_bottom:setTouchPriority(-(self.layerNum-1)*20-13)
    touchMask_bottom:setIsSallow(true)
    self.bottomSp=touchMask_bottom
    
    self.bgLayer = bgLayer
    return bgLayer
end

function CCListView:setNotTips(str)
    self.notTips=str
end

function CCListView:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(self.tvW,self.rowHeight)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local function clkFun()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if self.idTb and self.idTb[idx+1] and self.idTb[idx+1]>0 then
                if self.callFun then
                   self.callFun(idx+1)
                end
                if self.idTb[idx+1] ~= 99 then
                    if self.selectLb and tolua.cast(self.selectLb,"CCLabelTTF") then
                        local selectStr=""
                        if self.data and self.data[idx+1] and type(self.data[idx+1])=="string" then
                            selectStr=self.data[idx+1]
                        end
                        self.selectLb:setString(selectStr)
                        if self.params and self.params.fcolorTb and self.params.fcolorTb[idx+1] then
                            self.selectLb:setColor(self.params.fcolorTb[idx+1])
                        end
                    end
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),self.notTips or getlocal("task_tab3_fb_lab17"),30)
            end
            self.tv:setVisible(false)
            self.tv:setPosition(ccp(9999,0))
            self.topSp:setPosition(ccp(9999,0))
            self.bottomSp:setPosition(ccp(9999,0))
            self.touchMask:setPosition(ccp(9999,0)) 
        end
    end
    local pic=self:getPicName(1)
    if self.params and self.params.picName and self.params.picName[4] then
        pic=self.params.picName[4]
    end
    local itemBkg=LuaCCScale9Sprite:createWithSpriteFrameName(pic,CCRect(20, 20, 5, 5),clkFun)
    itemBkg:setContentSize(CCSizeMake(self.tvW,self.rowHeight))
    itemBkg:setPosition(ccp(0,0))
    itemBkg:setAnchorPoint(ccp(0,0))
    itemBkg:setTouchPriority(-(self.layerNum-1)*20-12)
    cell:addChild(itemBkg)
    
    local lbStr=self.data[idx+1]
    if lbStr then
        local descLb = GetTTFLabelWrap(lbStr,self.fontSize,CCSizeMake(self.tvW-20,0),kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(ccp(self.tvW*0.5,self.rowHeight/2))
        itemBkg:addChild(descLb)

        if self.idTb and self.idTb[idx+1] and self.idTb[idx+1]<1 then
            descLb:setColor(G_ColorRed)
        end
        if self.params and self.params.fcolorTb and self.params.fcolorTb[idx+1] then
            descLb:setColor(self.params.fcolorTb[idx+1])
        end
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

function CCListView:setDefLb(str)
    if self.selectLb then
        self.selectLb:setString(str)
    end
end

function CCListView:setData(data,idTb)
    self.data=data
    self.idTb=idTb
    self.cellLen=#self.idTb or self.cellLen
    self.tv:reloadData()
end

-- idx: 1=下拉框背景 2=按钮普通 3=按钮按下
function CCListView:getPicName(idx)
    if self.params and self.params.picName then
        return self.params.picName[idx]
    else
        -- if idx == 1 then
        --     return "cclv_bkg.png"
        -- elseif idx == 2 then
        --     return "cclv_btn1.png"
        -- else
        --     return "cclv_btn2.png"
        -- end

        if idx == 1 then
            return "newUI_numBkg.png"
        elseif idx == 2 then
            return "newUI_comboxBtn.png"
        else
            return "newUI_comboxBtn.png"
        end
    end
end

function CCListView:dispose()
    if self.touchMask then
        self.touchMask:removeFromParentAndCleanup(true)
        self.touchMask = nil
    end
    if self.tv then
        self.tv:removeFromParentAndCleanup(true)
        self.tv = nil
    end

    if self.topSp then
        self.topSp:removeFromParentAndCleanup(true)
        self.topSp = nil
    end

    if self.bottomSp then
        self.bottomSp:removeFromParentAndCleanup(true)
        self.bottomSp = nil
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self.selectLb = nil
    self.layerNum=nil
    self.callFun=nil
    self.data=nil
    self.idTb=nil
    self.cellLen = nil
    self.tvW = nil
    self.tvH = nil
    self = nil
end
