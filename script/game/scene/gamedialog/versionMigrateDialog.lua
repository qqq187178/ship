versionMigrateDialog=commonDialog:new()

function versionMigrateDialog:new(isVersionUpdateGuide)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.isVersionUpdateGuide=isVersionUpdateGuide

    G_ap("public/player/createRoleImage")
    return nc
end


--用户处理特殊需求,没有可以不写此方法
function versionMigrateDialog:doUserHandler()
	--背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local function nilFunc()
	end
	local bgSp = LuaCCScale9Sprite:create("boatImage/mainUi/activity/activeBgBig.jpg",CCRect(0, 0, 599, 864),CCRect(200, 196, 1, 1),nilFunc)
    
    bgSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20,self.bgLayer:getContentSize().height-90))
    bgSp:setAnchorPoint(ccp(0, 0))
    bgSp:setPosition(ccp(10,10))
    self.bgLayer:addChild(bgSp,2)

	local allTabsLayer = {}
	local circleTabs = {}
	local bgSize = CCSizeMake(bgSp:getContentSize().width - 80, 730)
	local rolePosY = 130
	if(G_isIphone5() == true)then
		rolePosY = 200
    elseif G_isIphoneX() == true then
        rolePosY = 250
	end
    local count = 4
    if(self.isVersionUpdateGuide and self.isVersionUpdateGuide==1)then
        count = 6
    end
    for i=1,count do
        local img = CCSprite:create("scene/versionMigrate/vm"..i..".jpg")  
        if(self.isVersionUpdateGuide and self.isVersionUpdateGuide==1)then
            img = CCSprite:create("scene/versionUpdateGuide/vm"..(i-1)..".jpg")  
        end    
        local tabLayer = CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
        tabLayer:setContentSize(bgSize)
        tabLayer:addChild(img)
        img:setAnchorPoint(ccp(0.5,0.5))
        img:setPosition(getCenterPoint(tabLayer))

        local circle1 = CCSprite:createWithSpriteFrameName("banben_circle1.png")
        local circle2 = CCSprite:createWithSpriteFrameName("banben_circle2.png")
        circleTabs[i] = circle1
        circle1:setTag(10+i)
        bgSp:addChild(circle1,2)
        circle1:setAnchorPoint(ccp(0.5,0.5))
        if(self.isVersionUpdateGuide and self.isVersionUpdateGuide==1)then
            circle1:setPosition(ccp(bgSp:getContentSize().width/2 - (50 * 4)/2 + 50/2 + (i - 1 ) * 50-50,rolePosY - 40))
        else
            circle1:setPosition(ccp(bgSp:getContentSize().width/2 - (50 * 4)/2 + 50/2 + (i - 1 ) * 50,rolePosY - 40))
        end
        
        
        circle2:setTag(1)
        circle1:addChild(circle2)
        circle2:setAnchorPoint(ccp(0.5,0.5))
        circle2:setPosition(getCenterPoint(circle1))

        if i==1 then
            tabLayer:setVisible(true)
            tabLayer:setPosition(ccp(40,rolePosY))
        else
            tabLayer:setVisible(false)
            tabLayer:setPosition(ccp(9999,rolePosY))
            circle2:setVisible(false)
        end
        bgSp:addChild(tabLayer,1)
        allTabsLayer[i] = tabLayer

        
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    -- 分页滑动
    -- 滑动之后触发页签点击

    local function touch(tag)
        for k,v in pairs(circleTabs) do
        	local circle2=v:getChildByTag(1)
            if v:getTag()~=10 +tag then
                circle2:setVisible(false)
            else
                circle2:setVisible(true)
            end
        end
    end

    require "luascript/script/componet/pageDialog"
    local pageLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=true
    pageLayer:create("panelItemBg.png",bgSize,CCRect(20, 20, 10, 10),bgSp,ccp(40,rolePosY),self.layerNum+1,page,allTabsLayer,isShowBg,isShowPageBtn,touch,nil,nil,nil,nil,nil,{"createRole_nextBtnLeft.png","createRole_nextBtnRight.png"})
end


function versionMigrateDialog:dispose()
    G_rp("public/player/createRoleImage")
    for i=1,4 do
    	CCTextureCache:sharedTextureCache():removeTextureForKey("scene/versionMigrate/vm"..i..".jpg")
    end
    
end





