# Roblox SSA Framework
This is a framework I made for myself which involves Single Script Architecture, meaning that every game has precisely
one client script and one server script. All components of the game are module scripts which are loaded by those
two scripts.

## Why I made this
After six years of roblox development, I've found that one of my greatest obstacles to finishing a Roblox game is
keeping my scripts organized. Roblox gives developers a lot of freedom in how they structure their code. That flexibility
is very useful, but as a game grows, it is easy to amass a lot of technical debt, which makes it significantly harder to
maintain or add features.

I was inspired by something called a module loader. Inspired by those, I created my own framework to change my
workflow and organization entirely.

This is also my first time using Rojo and Wally. I've always thought of the default studio script editor as sufficient
but I do want to implement version control and other cool features. I have grown quite tired of luau's type checking
system. It's a shell of what typescript is and lacks many features. Maybe using roblox-ts could be a possibility, but I've
never been that interested in it.

## Features
- Schema Validation: I'm using a library called [GreenTea](https://github.com/Corecii/GreenTea), which is like
[Zod](https://zod.dev/) but for luau. Since types are only at build time and don't exist at runtime, theres no
way to validate that dynamic tables actually are the correct type. Using GreenTea schemas, controllers, views and
services (which I will all call Systems) can be validated. The following is ensured:
    - All services and controllers must have a `Init` and `Start` method.
    - All views must have a `Init` and `Hydrate` method.
    - All Systems must have a GreenTea schema created for it.

- Dependency Injection: Systems can declare dependencies for the boostrapper to resolve and provide. It is able to 
catch naming and configuration mistakes. When something is named wrong, the error message is able to find the closest 
match in case of there being a typo or such. It uses the Levenshtein algorithm to compare the names of all other services 
to the one provided.

- Replicated state: I wanted to prioritize server-sided state with it only being replicated to the client instead of
trusting the client. State on the server is usually just a nested dictionary. When state changes are detected, it sends
the diff to the client and it does the necessary changes. For the client instead of being another nested dictionary of
primitives, it stores the state using [Fusion](https://github.com/dphfox/Fusion) state objects. This allows for reactive
state that I can bind to UI easily without having to manually check for changes and apply them to properties manually.
Most state will be global, shared across all clients, but some state can be player-targeted. This is useful for when you
want to keep game specific secrets between the players of the game, such as if someone is a murderer or sheriff.

- UI: Speaking of Fusion, that's the library I use for making UIs. Each View is what handles specific parts of the UI in game. Generally, a client sided Controller will contain state, while the View uses that state to hydrate its UI. I planned
on using Roact since I use React on the web, but for Roblox I feel as such that it is not practical. Unlike the web's
document model, Roblox's GUI system is actually made, for well, GUI. I generally will build out the base of the UI and
hydrate the UI elements that need to change or have interactability rather than building every component from scratch. 

- Shared utilies: Here I will put useful methods and functions that I tend to use in many parts of my game.