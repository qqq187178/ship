acOpenyearDialog=commonDialog:new()
function acOpenyearDialog:new( layerNum )
    local nc = {}
    setmetatable(nc,self)
    self.__index =self
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    self.layerNum=layerNum
    self.btnLayerNum = 2
    G_ap("public/acFtyx/acFtyx1") -- 福袋奖励弹窗界面
    G_ap("public/acKndj/acKndj")
    G_ap("public/acKndj/acKndjEffect")
    G_ap("public/acJszlg/acJszlgEff")       --任务宝箱特效
    G_ap("public/acYjqx/acYjqx") --进度条
    G_ap("public/acYjqx/acYjqx2") --进度条
    G_ap("public/acJszlg/acJszlgImages")  --宝箱图片
    return nc
end

-- function acOpenyearDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acOpenyearDialog:resetTab( )
    -- resetTab 这个方法最先执行，跨天刷数据，防止首次打开板子，创建后再刷新
    local vo=acOpenyearVoApi:getAcVo()
    if not G_isToday(vo.lastTime) then
        acOpenyearVoApi:refreshClear()
    end

    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function acOpenyearDialog:tabClick(idx,isEffect)
    if(isEffect)then
        PlayEffect(audioCfg.mouseClick)
    end
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:getDataByType(idx + 1)

end
function acOpenyearDialog:getDataByType(type)
    if(type==nil)then
      type=1
    end 
    if type==1 then
        if self.layerTab1 ==nil then
            self.acTab1=acOpenyearTab1:new(self.layerNum)
            self.layerTab1=self.acTab1:init()
            self.bgLayer:addChild(self.layerTab1,1);
        else
            self.acTab1:refresh()
        end
        self.layerTab1:setVisible(true)
        self.layerTab1:setPosition(ccp(0,0))
        
        if self.layerTab2 then
            self.layerTab2:setVisible(false)
            self.layerTab2:setPosition(ccp(99930,0))
        end
        if self.layerTab3~=nil then
            self.layerTab3:setVisible(false)
            self.layerTab3:setPosition(ccp(99930,0))
        end
    elseif type==2 then

        if self.layerTab2 ==nil then
            self.acTab2=acOpenyearTab2:new(self.layerNum)
            self.layerTab2=self.acTab2:init()
            self.bgLayer:addChild(self.layerTab2,1);
        end
        self.layerTab2:setVisible(true)
        self.layerTab2:setPosition(ccp(0,0))

        if self.layerTab1 then
            self.layerTab1:setVisible(false)
            self.layerTab1:setPosition(ccp(10000,0))
        end

        if self.layerTab3~=nil then
            self.layerTab3:setVisible(false)
            self.layerTab3:setPosition(ccp(99930,0))
        end    
    elseif type==3 then
        if self.layerTab3 ==nil then
            self.acTab3=acOpenyearTab3:new(self.layerNum)
            self.layerTab3=self.acTab3:init()
            self.bgLayer:addChild(self.layerTab3,1)
        end
        self.layerTab3:setVisible(true)
        self.layerTab3:setPosition(ccp(0,0))

        if self.layerTab1 then
            self.layerTab1:setVisible(false)
            self.layerTab1:setPosition(ccp(10000,0))
        end

        if self.layerTab2 then
            self.layerTab2:setVisible(false)
            self.layerTab2:setPosition(ccp(99930,0))
        end
        
    end
end



function acOpenyearDialog:initTableView()
    -- local function callback( ... )
    -- end
    -- local hd= LuaEventHandler:createHandler(callback)
    -- self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-65-120),nil)

    self:tabClick(0,false)

    -- -- 三个页签都要用，写到总板子中
    -- local pos=ccp(self.bgLayer:getContentSize().width-80,self.bgLayer:getContentSize().height-230)
    local tabStr={" ",getlocal("activity_openyear_tip1"),getlocal("activity_openyear_tip2"),getlocal("activity_openyear_tip3"),getlocal("activity_openyear_tip4"),getlocal("activity_openyear_tip5")," "}
    -- G_addMenuInfo(self.bgLayer,self.layerNum,pos,tabStr,nil,nil)

    local tb = {childNum = 5,strKeyTb = tabStr,anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-175), SizeOfTable(tabStr), "",tb)

    self.panelLineBg:setVisible(false)

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- local bkg1=CCSprite:create("public/openYear_bkg.jpg")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    -- bkg1:setAnchorPoint(ccp(0.5,1))
    -- bkg1:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160)
    -- self.bgLayer:addChild(bkg1)

    -- local function nilFunc()
    -- end
    -- local bkg2 =LuaCCScale9Sprite:createWithSpriteFrameName("openYear_bkg2.jpg",CCRect(25, 25, 2, 2),nilFunc)
    -- bkg2:setContentSize(CCSizeMake(bkg1:getContentSize().width,bkg1:getPositionY()-bkg1:getContentSize().height))
    -- bkg2:setAnchorPoint(ccp(0.5,0))
    -- bkg2:setPosition(ccp(G_VisibleSizeWidth*0.5,30))
    -- self.bgLayer:addChild(bkg2)
end

function acOpenyearDialog:tick()
    local vo=acOpenyearVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end

    self:refresh()

    self:setIconTipVisibleByIdx(acOpenyearVoApi:checkTab2Tip(),2)
    self:setIconTipVisibleByIdx(acOpenyearVoApi:checkTab3Tip(),3)
end

function acOpenyearDialog:refresh()
    local vo=acOpenyearVoApi:getAcVo()
    if not G_isToday(vo.lastTime) then
        acOpenyearVoApi:refreshClear()
        if self.acTab1 then
            self.acTab1:refresh()
        end
        if self.acTab2 then
            self.acTab2:refresh()
        end
        if self.acTab3 then
            self.acTab3:refresh()
        end
    end
end

function acOpenyearDialog:update()
    if self.acTab2 then
        self.acTab2:refresh()
    end
end

function acOpenyearDialog:dispose()
    G_rp("public/acFtyx/acFtyx1") -- 福袋奖励弹窗界面
    G_rp("public/acKndj/acKndj")
    G_rp("public/acJszlg/acJszlgEff")     --任务宝箱特效
    G_rp("public/acYjqx/acYjqx")
    G_rp("public/acYjqx/acYjqx2")
    G_rp("public/acJszlg/acJszlgImages")  --宝箱图片
    G_rp("public/acKndj/acKndjEffect")
    if self.layerTab1 then
        self.acTab1:dispose()
    end
    if self.layerTab2 then
        self.acTab2:dispose()
    end
    if self.layerTab3 then
        self.acTab3:dispose()
    end
    self.acTab1=nil
    self.acTab2=nil
    self.layerTab1=nil
    self.layerTab2=nil
end