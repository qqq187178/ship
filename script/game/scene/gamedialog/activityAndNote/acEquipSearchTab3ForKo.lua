acEquipSearchTab3ForKo={}

function acEquipSearchTab3ForKo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
    self.layerNum=nil
    self.selectedTabIndex=nil
    self.acEquipSearchDialog=nil

    self.bgLayer=nil
    self.backBg=nil
    self.spSize=100
    -- self.spTab={}

    return nc
end

function acEquipSearchTab3ForKo:init(layerNum,selectedTabIndex,acEquipSearchDialog)
    self.layerNum=layerNum
    self.selectedTabIndex=selectedTabIndex
    self.acEquipSearchDialog=acEquipSearchDialog
    self.bgLayer=CCLayer:create()
    
    local descStr=getlocal("activity_equipSearch_desForKo")
    local desTv, desLabel = G_LabelTableView(CCSizeMake(self.bgLayer:getContentSize().width-60,150),descStr,25,kCCTextAlignmentLeft)
    desTv:setAnchorPoint(ccp(0,0))
    desTv:setPosition(ccp(30, G_VisibleSize.height - 320))
    self.bgLayer:addChild(desTv)
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(50)

    self:initAwardPool()
    return self.bgLayer
end

function acEquipSearchTab3ForKo:initAwardPool()
    local capInSet = CCRect(20, 20, 10, 10)
    local function bgClick(hd,fn,idx)
    end
    local backBgHeight=550
    self.backBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,bgClick)
    self.backBg:setContentSize(CCSizeMake(G_VisibleSize.width-60,backBgHeight))
    self.backBg:setAnchorPoint(ccp(0,1))
    self.backBg:setPosition(ccp(30,G_VisibleSize.height - 350))
    self.bgLayer:addChild(self.backBg,1)


    -- local cfg=acEquipSearchVoApi:getEquipSearchCfg()
    local awardPool=acEquipSearchVoApi:getEquipSearchPool() or {}
    local row=math.ceil(SizeOfTable(awardPool)/5)
    for k,v in pairs(awardPool) do
        local px=20+self.spSize/2+((k-1)%5)*110
        local space=135
        local py=self.backBg:getContentSize().height-(math.ceil(k/5)-1)*space-self.spSize/2-23
        local function touch()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local content=acEquipSearchVoApi:formatContent(k)
            if content and SizeOfTable(content)>0 then
                smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_equipSearch_reward_include"),content,true,true,self.layerNum+1,nil,nil,nil,true)
            end

        end
        if v.aid then
            local icon
            print("v.aid: ",v.aid)
            local aid=v.aid
            local eType=string.sub(aid,1,1)
            if eType=="a" then
                icon=accessoryVoApi:getAccessoryIcon(aid,80,100,touch)
            elseif eType=="f" then
                icon=accessoryVoApi:getFragmentIcon(aid,80,100,touch)
            elseif eType=="p" then
                local pic=accessoryCfg.propCfg[aid].icon
                print("pic: ",pic)
                icon=LuaCCSprite:createWithSpriteFrameName(pic,touch)
            end
            if icon then
                icon:setAnchorPoint(ccp(0.5,0.5))
                local scale=self.spSize/icon:getContentSize().width
                icon:setScale(scale)
                icon:setPosition(ccp(px,py))
                icon:setTouchPriority(-(self.layerNum-1)*20-4)
                self.backBg:addChild(icon,1)
                -- table.insert(self.spTab,k,icon)
            end
        end
    end

end

function acEquipSearchTab3ForKo:dispose()
    self.layerNum=nil
    self.selectedTabIndex=nil
    self.acEquipSearchDialog=nil

    -- self.spTab=nil
    self.spSize=nil
    self.backBg=nil
    self.bgLayer=nil
    self=nil
end






